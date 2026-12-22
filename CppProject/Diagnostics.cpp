#include "Diagnostics.hpp"

#include <QCoreApplication>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QLockFile>
#include <QMutex>
#include <QMutexLocker>
#include <QStandardPaths>
#include <QSysInfo>

#include <atomic>
#include <cstdio>
#include <cstring>
#include <exception>
#include <iterator>
#include <stdexcept>
#include <string>
#include <typeinfo>
#include <vector>

#ifdef OS_WINDOWS
#define NOMINMAX
#include <Windows.h>
#include <DbgHelp.h>
#else
#include <csignal>
#include <fcntl.h>
#include <unistd.h>
#if OS_MAC
#include <mach-o/dyld.h>
#endif
#endif

namespace CppProject
{
	namespace
	{
		QString executableFilePath;
		QString logDirectory;
		QString crashDirectory;
		QString activeLogFile;
		QString appVersion;
		QLockFile* logLock = nullptr;
		QMutex logMutex;
		std::atomic_bool verboseLogging = false;
		bool initialized = false;
		bool storageAvailable = false;

#ifdef OS_WINDOWS
		wchar_t nativeCrashDirectory[32768] = {};
		char nativeLogFilePath[4096] = {};
		char nativeSymbolSearchPath[4096] = {};
		char nativeSystemInfo[512] = "unknown";
		char nativeAppVersion[256] = "unknown";
		volatile LONG nativeCrashCounter = 0;
		volatile LONG nativeCrashHandling = 0;
		QString ResolveExecutablePath(const QString& providedPath)
		{
			wchar_t path[32768] = {};
			DWORD length = GetModuleFileNameW(nullptr, path, DWORD(std::size(path)));
			if (length > 0 && length < std::size(path))
				return QString::fromWCharArray(path, int(length));

			return providedPath;
		}
#else
		char nativeSignalReportPath[4096] = {};
		char nativeSignalLogFilePath[4096] = {};
		QString ResolveExecutablePath(const QString& providedPath)
		{
#if OS_MAC
			uint32_t length = 0;
			_NSGetExecutablePath(nullptr, &length);
			if (length > 0)
			{
				std::vector<char> path(length);
				if (_NSGetExecutablePath(path.data(), &length) == 0)
					return QFileInfo(QString::fromLocal8Bit(path.data())).canonicalFilePath();
			}
#else
			char path[4096] = {};
			ssize_t length = readlink("/proc/self/exe", path, sizeof(path) - 1);
			if (length > 0)
				return QString::fromLocal8Bit(path, int(length));
#endif
			return providedPath;
		}
#endif

		QString NewCrashReportPath()
		{
			static std::atomic_uint sequence = 0;
			QString name = QString("crash-%1-%2-%3.txt")
				.arg(QDateTime::currentDateTime().toString("yyyyMMdd-HHmmss-zzz"))
				.arg(QCoreApplication::applicationPid())
				.arg(sequence.fetch_add(1));
			return QDir(crashDirectory).filePath(name);
		}

		bool CreateStorageDirectories(const QString& root)
		{
			QDir rootDirectory(root);
			return rootDirectory.mkpath("logs") && rootDirectory.mkpath("crash reports");
		}

		void RotateLogs()
		{
			QString latest = QDir(logDirectory).filePath("latest.log");
			if (!QFileInfo::exists(latest))
				return;

			for (int index = 5; index >= 2; index--)
			{
				QString previous = QDir(logDirectory).filePath(QString("previous-%1.log").arg(index - 1));
				QString next = QDir(logDirectory).filePath(QString("previous-%1.log").arg(index));
				QFile::remove(next);
				QFile::rename(previous, next);
			}

			QString firstPrevious = QDir(logDirectory).filePath("previous-1.log");
			QFile::remove(firstPrevious);
			if (!QFile::rename(latest, firstPrevious))
				std::fprintf(stderr, "Mine-imator: could not archive %s\n", latest.toLocal8Bit().constData());
		}

		void WriteLog(const char* severity, const QString& text)
		{
			QMutexLocker lock(&logMutex);
			QString line = QString("%1 [%2] %3\n")
				.arg(QDateTime::currentDateTime().toString("yyyy-MM-dd hh:mm:ss.zzz"), QString::fromLatin1(severity), text);
			QByteArray bytes = line.toUtf8();
			QFile file(activeLogFile);
			if (!storageAvailable || !file.open(QIODevice::WriteOnly | QIODevice::Append))
			{
				std::fprintf(stderr, "%s", bytes.constData());
				return;
			}

			file.write(bytes);
			file.flush();
		}

#ifdef OS_WINDOWS
		void CopyToNativePath(wchar_t* destination, size_t capacity, const QString& path)
		{
			std::wstring value = QDir::toNativeSeparators(path).toStdWString();
			wcsncpy_s(destination, capacity, value.c_str(), _TRUNCATE);
		}

		void NativeWriteFile(const wchar_t* path, const char* text)
		{
			HANDLE file = CreateFileW(path, GENERIC_WRITE, FILE_SHARE_READ, nullptr, CREATE_NEW, FILE_ATTRIBUTE_NORMAL, nullptr);
			if (file == INVALID_HANDLE_VALUE)
				return;

			DWORD written = 0;
			size_t length = 0;
			while (text[length])
				length++;
			WriteFile(file, text, DWORD(length), &written, nullptr);
			FlushFileBuffers(file);
			CloseHandle(file);
		}

		void AppendNativeStackTrace(char* report, size_t capacity, EXCEPTION_POINTERS* pointers)
		{
			strncat_s(report, capacity, "Stack trace:\r\n", _TRUNCATE);
			if (!pointers || !pointers->ContextRecord)
			{
				strncat_s(report, capacity, "  Stack context unavailable\r\n", _TRUNCATE);
				return;
			}

			HANDLE process = GetCurrentProcess();
			SymSetOptions(SymGetOptions() | SYMOPT_LOAD_LINES | SYMOPT_UNDNAME | SYMOPT_DEFERRED_LOADS);
			SymInitialize(process, nativeSymbolSearchPath, TRUE);
			CONTEXT context = *pointers->ContextRecord;
			STACKFRAME64 frame = {};
#if defined(_M_X64)
			DWORD machineType = IMAGE_FILE_MACHINE_AMD64;
			frame.AddrPC.Offset = context.Rip;
			frame.AddrStack.Offset = context.Rsp;
			frame.AddrFrame.Offset = context.Rbp;
#elif defined(_M_IX86)
			DWORD machineType = IMAGE_FILE_MACHINE_I386;
			frame.AddrPC.Offset = context.Eip;
			frame.AddrStack.Offset = context.Esp;
			frame.AddrFrame.Offset = context.Ebp;
#else
			strncat_s(report, capacity, "  Stack walking is not supported on this architecture\r\n", _TRUNCATE);
			return;
#endif
			frame.AddrPC.Mode = AddrModeFlat;
			frame.AddrStack.Mode = AddrModeFlat;
			frame.AddrFrame.Mode = AddrModeFlat;

			for (int index = 0; index < 32; index++)
			{
				if (!StackWalk64(machineType, process, GetCurrentThread(), &frame, &context, nullptr,
					SymFunctionTableAccess64, SymGetModuleBase64, nullptr) || frame.AddrPC.Offset == 0)
					break;

				char line[512] = {};
				DWORD64 displacement = 0;
				char symbolBuffer[sizeof(SYMBOL_INFO) + MAX_SYM_NAME] = {};
				SYMBOL_INFO* symbol = reinterpret_cast<SYMBOL_INFO*>(symbolBuffer);
				symbol->SizeOfStruct = sizeof(SYMBOL_INFO);
				symbol->MaxNameLen = MAX_SYM_NAME;
				if (SymFromAddr(process, frame.AddrPC.Offset, &displacement, symbol))
					_snprintf_s(line, sizeof(line), _TRUNCATE, "  #%02d 0x%llX %s + 0x%llX\r\n", index,
						frame.AddrPC.Offset, symbol->Name, displacement);
				else
					_snprintf_s(line, sizeof(line), _TRUNCATE, "  #%02d 0x%llX\r\n", index, frame.AddrPC.Offset);
				strncat_s(report, capacity, line, _TRUNCATE);
			}
		}

		LONG WINAPI NativeExceptionFilter(EXCEPTION_POINTERS* exceptionPointers)
		{
			Diagnostics::WriteNativeCrashReport(exceptionPointers);
			return EXCEPTION_EXECUTE_HANDLER;
		}
#else
		const char* SignalName(int signalNumber)
		{
			switch (signalNumber)
			{
				case SIGABRT: return "SIGABRT (abort)";
				case SIGFPE: return "SIGFPE (arithmetic fault)";
				case SIGILL: return "SIGILL (illegal instruction)";
				case SIGSEGV: return "SIGSEGV (invalid memory access)";
#ifdef SIGBUS
				case SIGBUS: return "SIGBUS (bus error)";
#endif
				default: return "unknown signal";
			}
		}

		void WriteInteger(int file, int value)
		{
			char digits[16];
			int count = 0;
			unsigned int number = value < 0 ? unsigned int(-value) : unsigned int(value);
			do
			{
				digits[count++] = char('0' + number % 10);
				number /= 10;
			} while (number && count < int(sizeof(digits)));
			if (value < 0)
				digits[count++] = '-';
			while (count > 0)
				write(file, &digits[--count], 1);
		}

		void NativeSignalHandler(int signalNumber)
		{
			int file = open(nativeSignalReportPath, O_WRONLY | O_CREAT | O_EXCL, 0600);
			if (file >= 0)
			{
				static const char heading[] = "Mine-imator native crash report\nSignal: ";
				static const char process[] = "\nProcess ID: ";
				static const char ending[] = "\nThe process terminated after writing this report.\n";
				const char* name = SignalName(signalNumber);
				write(file, heading, sizeof(heading) - 1);
				size_t nameLength = 0;
				while (name[nameLength])
					nameLength++;
				write(file, name, nameLength);
				write(file, " (", 2);
				WriteInteger(file, signalNumber);
				write(file, ")", 1);
				write(file, process, sizeof(process) - 1);
				WriteInteger(file, int(getpid()));
				write(file, "\nLog file: ", 11);
				size_t logPathLength = 0;
				while (nativeSignalLogFilePath[logPathLength])
					logPathLength++;
				write(file, nativeSignalLogFilePath, logPathLength);
				write(file, "\n", 1);
				write(file, ending, sizeof(ending) - 1);
				fsync(file);
				close(file);
			}
			_exit(128 + signalNumber);
		}
#endif

		void TerminateHandler()
		{
			QString details = "The process terminated because a C++ exception was not handled.";
			try
			{
				if (std::exception_ptr exception = std::current_exception())
					std::rethrow_exception(exception);
			}
			catch (const std::exception& exception)
			{
				details = QString("%1: %2").arg(QString::fromLatin1(typeid(exception).name()), QString::fromLocal8Bit(exception.what()));
			}
			catch (const QString& exception)
			{
				details = exception;
			}
			catch (...)
			{
				details = "A non-standard C++ exception was not handled.";
			}

			QString reportPath = Diagnostics::WriteCrashReport("Unhandled C++ exception", details);
			if (!reportPath.isEmpty())
				Diagnostics::LogError("Unhandled C++ exception. Crash report: " + reportPath);
			std::_Exit(1);
		}
	}

	bool Diagnostics::Initialize(const QString& providedExecutablePath)
	{
		if (initialized)
			return storageAvailable;

		executableFilePath = ResolveExecutablePath(providedExecutablePath);
		if (executableFilePath.isEmpty())
			executableFilePath = QCoreApplication::applicationFilePath();
		QString installRoot = QFileInfo(executableFilePath).absolutePath();
		if (installRoot.isEmpty())
			installRoot = QDir::currentPath();

		storageAvailable = CreateStorageDirectories(installRoot);
		if (!storageAvailable)
		{
			QString fallbackRoot = QStandardPaths::writableLocation(QStandardPaths::AppLocalDataLocation);
			if (fallbackRoot.isEmpty())
				fallbackRoot = QDir::home().filePath("Mine-imator");
			storageAvailable = CreateStorageDirectories(fallbackRoot);
			installRoot = fallbackRoot;
			std::fprintf(stderr, "Mine-imator: install folder is not writable; diagnostics will use %s\n", fallbackRoot.toLocal8Bit().constData());
		}

		logDirectory = QDir(installRoot).filePath("logs");
		crashDirectory = QDir(installRoot).filePath("crash reports");
		QString latestLog = QDir(logDirectory).filePath("latest.log");
		if (storageAvailable)
		{
			logLock = new QLockFile(QDir(logDirectory).filePath(".mine-imator.lock"));
			if (logLock->tryLock(0))
			{
				RotateLogs();
				activeLogFile = latestLog;
			}
			else
			{
				activeLogFile = QDir(logDirectory).filePath(QString("session-%1.log").arg(QCoreApplication::applicationPid()));
				std::fprintf(stderr, "Mine-imator: another instance owns latest.log; writing to %s\n", activeLogFile.toLocal8Bit().constData());
			}
		}
		else
			activeLogFile = latestLog;

		initialized = true;

#ifdef OS_WINDOWS
		CopyToNativePath(nativeCrashDirectory, std::size(nativeCrashDirectory), crashDirectory);
		QByteArray nativeLogPath = activeLogFile.toUtf8();
		strncpy_s(nativeLogFilePath, sizeof(nativeLogFilePath), nativeLogPath.constData(), _TRUNCATE);
		QByteArray nativeSymbolPath = QFile::encodeName(QFileInfo(executableFilePath).absolutePath());
		strncpy_s(nativeSymbolSearchPath, sizeof(nativeSymbolSearchPath), nativeSymbolPath.constData(), _TRUNCATE);
		QByteArray systemInfo = QString("%1 (%2), Qt %3")
			.arg(QSysInfo::prettyProductName(), QSysInfo::currentCpuArchitecture(), QString::fromLatin1(qVersion())).toUtf8();
		strncpy_s(nativeSystemInfo, sizeof(nativeSystemInfo), systemInfo.constData(), _TRUNCATE);
#else
		QString signalReportPath = QDir(crashDirectory).filePath(QString("crash-native-%1-%2.txt")
			.arg(QDateTime::currentDateTime().toString("yyyyMMdd-HHmmss-zzz"), QString::number(QCoreApplication::applicationPid())));
		QByteArray pathBytes = QFile::encodeName(signalReportPath);
		qstrncpy(nativeSignalReportPath, pathBytes.constData(), sizeof(nativeSignalReportPath));
		QByteArray nativeLogPath = QFile::encodeName(activeLogFile);
		qstrncpy(nativeSignalLogFilePath, nativeLogPath.constData(), sizeof(nativeSignalLogFilePath));
#endif

		LogInfo("Session started");
		LogInfo("Executable: " + executableFilePath);
		if (!storageAvailable)
			LogError("Could not create the logs or crash reports folders; diagnostics may be unavailable.");
		return storageAvailable;
	}

	void Diagnostics::InstallCrashHandlers()
	{
		std::set_terminate(TerminateHandler);
#ifdef OS_WINDOWS
		SetUnhandledExceptionFilter(NativeExceptionFilter);
#else
		struct sigaction action = {};
		action.sa_handler = NativeSignalHandler;
		action.sa_flags = SA_RESETHAND;
		sigemptyset(&action.sa_mask);
		sigaction(SIGABRT, &action, nullptr);
		sigaction(SIGFPE, &action, nullptr);
		sigaction(SIGILL, &action, nullptr);
		sigaction(SIGSEGV, &action, nullptr);
#ifdef SIGBUS
		sigaction(SIGBUS, &action, nullptr);
#endif
#endif
	}

	void Diagnostics::SetVerboseLogging(bool enabled)
	{
		verboseLogging.store(enabled);
	}

	bool Diagnostics::IsVerboseLogging()
	{
		return verboseLogging.load();
	}

	void Diagnostics::SetApplicationVersion(const QString& version)
	{
		appVersion = version;
#ifdef OS_WINDOWS
		QByteArray utf8 = version.toUtf8();
		strncpy_s(nativeAppVersion, sizeof(nativeAppVersion), utf8.constData(), _TRUNCATE);
#endif
	}

	QString Diagnostics::LogFilePath()
	{
		return activeLogFile;
	}

	QString Diagnostics::CrashReportDirectory()
	{
		return crashDirectory;
	}

	void Diagnostics::LogInfo(const QString& text)
	{
		WriteLog("INFO", text);
	}

	void Diagnostics::LogDebug(const QString& text)
	{
		if (IsVerboseLogging())
			WriteLog("DEBUG", text);
	}

	void Diagnostics::LogWarning(const QString& text)
	{
		WriteLog("WARNING", text);
	}

	void Diagnostics::LogError(const QString& text)
	{
		WriteLog("ERROR", text);
	}

	void Diagnostics::LogApplicationMessage(const QString& text)
	{
		if (IsVerboseLogging())
		{
			LogInfo(text);
			return;
		}

		QString lowerText = text.toLower();
		if (lowerText.startsWith("test frame:") || lowerText.startsWith("test image:") || lowerText.startsWith("tests complete:"))
		{
			LogInfo(text);
			return;
		}

		if (lowerText.contains("error") || lowerText.contains("failed") || lowerText.contains("failure") ||
			lowerText.contains("could not") || lowerText.contains("unable to") || lowerText.contains("invalid"))
		{
			LogError(text);
			return;
		}

		if (lowerText.contains("warning") || lowerText.contains("unsupported"))
		{
			LogWarning(text);
			return;
		}

		LogDebug(text);
	}

	QString Diagnostics::WriteCrashReport(const QString& title, const QString& details)
	{
		if (crashDirectory.isEmpty())
			return QString();

		QString path = NewCrashReportPath();
		QFile file(path);
		if (!file.open(QIODevice::WriteOnly | QIODevice::NewOnly))
		{
			std::fprintf(stderr, "Mine-imator: could not create crash report %s\n", path.toLocal8Bit().constData());
			return QString();
		}

		QString report = QString(
			"Mine-imator crash report\n"
			"Time: %1\n"
			"Application: %2\n"
			"Version: %3\n"
			"Operating system: %4 (%5 %6)\n"
			"Architecture: %7\n"
			"Qt version: %8\n"
			"Executable: %9\n"
			"Working directory: %10\n"
			"Log file: %11\n"
			"\nFailure: %12\n"
			"Details:\n%13\n")
			.arg(QDateTime::currentDateTime().toString(Qt::ISODateWithMs))
			.arg(QCoreApplication::applicationName().isEmpty() ? QString("Mine-imator") : QCoreApplication::applicationName())
			.arg(appVersion.isEmpty() ? QString("unknown") : appVersion)
			.arg(QSysInfo::prettyProductName())
			.arg(QSysInfo::kernelType())
			.arg(QSysInfo::kernelVersion())
			.arg(QSysInfo::currentCpuArchitecture())
			.arg(QString::fromLatin1(qVersion()))
			.arg(executableFilePath)
			.arg(QDir::currentPath())
			.arg(activeLogFile)
			.arg(title)
			.arg(details);

		QByteArray reportBytes = report.toUtf8();
		if (file.write(reportBytes) != reportBytes.size() || !file.flush())
		{
			file.close();
			QFile::remove(path);
			std::fprintf(stderr, "Mine-imator: could not write crash report %s\n", path.toLocal8Bit().constData());
			return QString();
		}
		file.close();
		return path;
	}

	void Diagnostics::WriteNativeCrashReport(void* exceptionPointers)
	{
#ifdef OS_WINDOWS
		if (InterlockedExchange(&nativeCrashHandling, 1))
			return;

		SYSTEMTIME time;
		GetLocalTime(&time);
		LONG sequence = InterlockedIncrement(&nativeCrashCounter);
		wchar_t reportPath[32768];
		wchar_t dumpPath[32768];
		_snwprintf_s(reportPath, std::size(reportPath), _TRUNCATE,
			L"%s\\crash-%04u%02u%02u-%02u%02u%02u-%03u-%lu-%ld.txt",
			nativeCrashDirectory, time.wYear, time.wMonth, time.wDay, time.wHour, time.wMinute, time.wSecond,
			time.wMilliseconds, GetCurrentProcessId(), sequence);
		_snwprintf_s(dumpPath, std::size(dumpPath), _TRUNCATE,
			L"%s\\crash-%04u%02u%02u-%02u%02u%02u-%03u-%lu-%ld.dmp",
			nativeCrashDirectory, time.wYear, time.wMonth, time.wDay, time.wHour, time.wMinute, time.wSecond,
			time.wMilliseconds, GetCurrentProcessId(), sequence);

		EXCEPTION_POINTERS* pointers = static_cast<EXCEPTION_POINTERS*>(exceptionPointers);
		DWORD code = pointers && pointers->ExceptionRecord ? pointers->ExceptionRecord->ExceptionCode : 0;
		void* address = pointers && pointers->ExceptionRecord ? pointers->ExceptionRecord->ExceptionAddress : nullptr;
		const char* description = "Unknown native exception";
		char accessDetails[256] = "not applicable";
		switch (code)
		{
			case EXCEPTION_ACCESS_VIOLATION: description = "Access violation (invalid memory read/write/execute)"; break;
			case EXCEPTION_ARRAY_BOUNDS_EXCEEDED: description = "Array bounds exceeded"; break;
			case EXCEPTION_BREAKPOINT: description = "Breakpoint exception"; break;
			case EXCEPTION_FLT_DIVIDE_BY_ZERO: description = "Floating-point division by zero"; break;
			case EXCEPTION_ILLEGAL_INSTRUCTION: description = "Illegal instruction"; break;
			case EXCEPTION_INT_DIVIDE_BY_ZERO: description = "Integer division by zero"; break;
			case EXCEPTION_PRIV_INSTRUCTION: description = "Privileged instruction"; break;
			case EXCEPTION_STACK_OVERFLOW: description = "Stack overflow"; break;
			case 0xE0424242: description = "Mine-imator diagnostics native crash test"; break;
		}
		if (code == EXCEPTION_ACCESS_VIOLATION && pointers && pointers->ExceptionRecord && pointers->ExceptionRecord->NumberParameters >= 2)
		{
			const char* operation = "unknown operation";
			switch (pointers->ExceptionRecord->ExceptionInformation[0])
			{
				case 0: operation = "read"; break;
				case 1: operation = "write"; break;
				case 8: operation = "execute"; break;
			}
			_snprintf_s(accessDetails, sizeof(accessDetails), _TRUNCATE, "%s at address 0x%llX", operation,
				static_cast<unsigned long long>(pointers->ExceptionRecord->ExceptionInformation[1]));
		}
		HANDLE dump = CreateFileW(dumpPath, GENERIC_WRITE, FILE_SHARE_READ, nullptr, CREATE_NEW, FILE_ATTRIBUTE_NORMAL, nullptr);
		bool dumpWritten = false;
		DWORD dumpError = ERROR_SUCCESS;
		if (dump != INVALID_HANDLE_VALUE)
		{
			MINIDUMP_EXCEPTION_INFORMATION exceptionInfo = { GetCurrentThreadId(), pointers, FALSE };
			dumpWritten = MiniDumpWriteDump(GetCurrentProcess(), GetCurrentProcessId(), dump,
 			MINIDUMP_TYPE(MiniDumpNormal | MiniDumpWithThreadInfo | MiniDumpWithUnloadedModules | MiniDumpWithIndirectlyReferencedMemory),
				pointers ? &exceptionInfo : nullptr, nullptr, nullptr) != FALSE;
			if (!dumpWritten)
				dumpError = GetLastError();
			CloseHandle(dump);
			if (!dumpWritten)
				DeleteFileW(dumpPath);
		}
		else
			dumpError = GetLastError();

		char dumpPathUtf8[4096] = {};
		WideCharToMultiByte(CP_UTF8, 0, dumpPath, -1, dumpPathUtf8, int(sizeof(dumpPathUtf8)), nullptr, nullptr);
		char report[16384] = {};
		char dumpStatus[128] = {};
		if (dumpWritten)
			strcpy_s(dumpStatus, "written");
		else
			_snprintf_s(dumpStatus, sizeof(dumpStatus), _TRUNCATE, "failed, Windows error %lu", dumpError);
		_snprintf_s(report, sizeof(report), _TRUNCATE,
			"Mine-imator native crash report\r\n"
			"Time: %04u-%02u-%02u %02u:%02u:%02u.%03u\r\n"
			"Process ID: %lu\r\n"
			"Version: %s\r\n"
			"System: %s\r\n"
			"Exception: %s\r\n"
			"Exception code: 0x%08lX\r\n"
			"Exception address: %p\r\n"
			"Access details: %s\r\n"
			"Minidump: %s\r\n"
			"Minidump status: %s\r\n"
			"Log file: %s\r\n\r\n",
			time.wYear, time.wMonth, time.wDay, time.wHour, time.wMinute, time.wSecond, time.wMilliseconds,
			GetCurrentProcessId(), nativeAppVersion, nativeSystemInfo, description, code, address, accessDetails, dumpPathUtf8,
			dumpStatus,
			nativeLogFilePath);
		AppendNativeStackTrace(report, sizeof(report), pointers);
		NativeWriteFile(reportPath, report);
#else
		Q_UNUSED(exceptionPointers);
#endif
	}
}