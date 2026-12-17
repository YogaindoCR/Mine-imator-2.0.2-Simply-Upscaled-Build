#pragma once

#include <cmath>
#include <cstdint>

namespace CppProject
{
	namespace legacy_block_cache
	{
		inline bool MapFaceUv(const double* u, const double* v, int count,
			int legacySheetWidth, int legacySheetHeight, int sheetWidth, int sheetHeight,
			double* mappedU, double* mappedV)
		{
			if (!u || !v || !mappedU || !mappedV || count < 3 || count > 4 ||
				legacySheetWidth <= 0 || legacySheetHeight <= 0 || sheetWidth <= 0 || sheetHeight <= 0)
				return false;

			double centerU = 0, centerV = 0;
			for (int i = 0; i < count; i++)
			{
				if (!std::isfinite(u[i]) || !std::isfinite(v[i]))
					return false;

				centerU += u[i];
				centerV += v[i];
			}

			if (!std::isfinite(centerU) || !std::isfinite(centerV))
				return false;

			const double scaledCenterU = centerU * legacySheetWidth / count;
			const double scaledCenterV = centerV * legacySheetHeight / count;
			if (!std::isfinite(scaledCenterU) || !std::isfinite(scaledCenterV) ||
				scaledCenterU < 0 || scaledCenterU >= legacySheetWidth ||
				scaledCenterV < 0 || scaledCenterV >= legacySheetHeight)
				return false;

			const int col = static_cast<int>(std::floor(scaledCenterU));
			const int row = static_cast<int>(std::floor(scaledCenterV));
			if (col < 0 || col >= legacySheetWidth || row < 0 || row >= legacySheetHeight)
				return false;

			const int64_t slot = int64_t(row) * legacySheetWidth + col;
			if (slot >= int64_t(sheetWidth) * sheetHeight)
				return false;

			const int targetCol = int(slot % sheetWidth);
			const int targetRow = int(slot / sheetWidth);
			for (int i = 0; i < count; i++)
			{
				mappedU[i] = (targetCol + u[i] * legacySheetWidth - col) / sheetWidth;
				mappedV[i] = (targetRow + v[i] * legacySheetHeight - row) / sheetHeight;
				if (!std::isfinite(mappedU[i]) || !std::isfinite(mappedV[i]))
					return false;
			}

			return true;
		}
	}
}