#include "Generated/Scripts.hpp"
#include "Diagnostics.hpp"

namespace CppProject
{
	void Printer::Line(QString text)
	{
		int ind = indent;
		while (ind--)
			text.insert(0, "   ");

		Diagnostics::LogInfo(text);
	}

	void Printer::Debug(QString text)
	{
		int ind = indent;
		while (ind--)
			text.insert(0, "   ");

		Diagnostics::LogDebug(text);

	}

	void Printer::Warning(QString text)
	{
		Diagnostics::LogWarning(text);
	}

	void Printer::Fatal(QString text)
	{
		Diagnostics::LogError(text);
		throw text;
	}

	RealType Random::Get(RealType max)
	{
		ThreadData& data = threadData[omp_get_thread_num()];
		return data.dist(data.gen) * max;
	}

	void Random::Set(IntType seed)
	{
		ThreadData& data = threadData[omp_get_thread_num()];
		data.seed = seed;
		data.gen = std::mt19937(data.seed);
	}

	uint16_t Random::GetSeed()
	{
		ThreadData& data = threadData[omp_get_thread_num()];
		return data.seed;
	}
}
