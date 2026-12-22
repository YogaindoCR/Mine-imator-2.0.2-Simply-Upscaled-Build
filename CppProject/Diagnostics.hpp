#pragma once

#include <QString>

namespace CppProject
{
	struct Diagnostics
	{
		static bool Initialize(const QString& executablePath);
		static void InstallCrashHandlers();
		static void SetVerboseLogging(bool enabled);
		static bool IsVerboseLogging();
		static void SetApplicationVersion(const QString& version);
		static QString LogFilePath();
		static QString CrashReportDirectory();
		static void LogInfo(const QString& text);
		static void LogDebug(const QString& text);
		static void LogWarning(const QString& text);
		static void LogError(const QString& text);
		static void LogApplicationMessage(const QString& text);
		static QString WriteCrashReport(const QString& title, const QString& details);
		static void WriteNativeCrashReport(void* exceptionPointers);
	};
}