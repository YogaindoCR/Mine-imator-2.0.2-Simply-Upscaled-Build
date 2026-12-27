#include "Asset/Video.hpp"
#include "Asset/SpatialAudio.hpp"

#include <QCoreApplication>
#include <cmath>
#include <iostream>
#include <stdexcept>

extern "C"
{
	#include <libavformat/avformat.h>
}

static void Require(bool condition, const char* message)
{
	if (!condition)
		throw std::runtime_error(message);
}

static void MakeFixture(const QString& filename, bool audio)
{
	AVFormatContext* output = nullptr;
	QByteArray path = filename.toUtf8();
	Require(avformat_alloc_output_context2(&output, nullptr, "mov", path.constData()) >= 0 && output, "MOV allocation");
	AVStream* video = avformat_new_stream(output, nullptr);
	Require(video, "Video stream allocation");
	video->time_base = { 1, 2 };
	video->avg_frame_rate = { 2, 1 };
	video->codecpar->codec_type = AVMEDIA_TYPE_VIDEO;
	video->codecpar->codec_id = AV_CODEC_ID_RAWVIDEO;
	video->codecpar->format = AV_PIX_FMT_RGB24;
	video->codecpar->width = 16;
	video->codecpar->height = 16;
	video->codecpar->bits_per_coded_sample = 24;
	AVStream* sound = nullptr;
	if (audio)
	{
		sound = avformat_new_stream(output, nullptr);
		Require(sound, "Audio stream allocation");
		sound->time_base = { 1, 44100 };
		sound->codecpar->codec_type = AVMEDIA_TYPE_AUDIO;
		sound->codecpar->codec_id = AV_CODEC_ID_PCM_S16LE;
		sound->codecpar->sample_rate = 44100;
		av_channel_layout_default(&sound->codecpar->ch_layout, 2);
		sound->codecpar->bits_per_coded_sample = 16;
		sound->codecpar->block_align = 4;
		sound->codecpar->bit_rate = 44100 * 32;
	}
	Require(avio_open(&output->pb, path.constData(), AVIO_FLAG_WRITE) >= 0, "MOV open");
	Require(avformat_write_header(output, nullptr) >= 0, "MOV header");
	AVPacket* packet = av_packet_alloc();
	Require(packet, "Packet allocation");
	for (int f = 0; f < 6; f++)
	{
		Require(av_new_packet(packet, 16 * 16 * 3) >= 0, "Video packet allocation");
		for (int pixel = 0; pixel < 16 * 16; pixel++)
			for (int c = 0; c < 3; c++)
				packet->data[pixel * 3 + c] = c == f % 3 ? 255 : 0;
		packet->stream_index = video->index;
		packet->pts = packet->dts = f;
		packet->duration = 1;
		packet->flags = AV_PKT_FLAG_KEY;
		av_packet_rescale_ts(packet, { 1, 2 }, video->time_base);
		Require(av_interleaved_write_frame(output, packet) >= 0, "Write video");
		av_packet_unref(packet);
		if (sound)
		{
			Require(av_new_packet(packet, 22050 * 4) >= 0, "Audio packet allocation");
			int16_t* samples = reinterpret_cast<int16_t*>(packet->data);
			for (int s = 0; s < 22050; s++)
				samples[s * 2] = samples[s * 2 + 1] = (int16_t)(8000 * std::sin((f * 22050 + s) * 440 * 6.283185307179586 / 44100));
			packet->stream_index = sound->index;
			packet->pts = packet->dts = f * 22050;
			packet->duration = 22050;
			av_packet_rescale_ts(packet, { 1, 44100 }, sound->time_base);
			Require(av_interleaved_write_frame(output, packet) >= 0, "Write audio");
			av_packet_unref(packet);
		}
	}
	Require(av_write_trailer(output) >= 0, "MOV trailer");
	av_packet_free(&packet);
	avio_closep(&output->pb);
	avformat_free_context(output);
}

int main(int argc, char** argv)
{
	QCoreApplication app(argc, argv);
	try
	{
		Require(argc == 2, "Expected fixture directory");
		Require(CppProject::SpatialAudioAttenuation(0, 100, 1) == 1, "Full volume at origin");
		Require(std::abs(CppProject::SpatialAudioAttenuation(50, 100, 1) - 0.5) < 0.000001, "Linear attenuation");
		Require(std::abs(CppProject::SpatialAudioAttenuation(50, 100, 2) - 0.25) < 0.000001, "Adjustable falloff");
		Require(CppProject::SpatialAudioAttenuation(100, 100, 1) == 0 &&
			CppProject::SpatialAudioAttenuation(200, 100, 1) == 0, "Silence at and outside radius");
		QString path = QString::fromLocal8Bit(argv[1]) + "\\video.mov";
		MakeFixture(path, true);
		CppProject::Video video(path);
		Require(video.valid && video.hasAudio && std::abs(video.duration - 3) < 0.01, "Video metadata");
		for (double seconds : { 0.0, 0.49, 0.5, 1.0, 2.5, 0.5, 0.0, 100.0 })
		{
			video.FrameAt(seconds);
			Require(video.valid && video.image.size() == QSize(16, 16), "Decoded video image");
			QColor pixel = video.image.pixelColor(8, 8);
			int expected = std::min(5, (int)(seconds * 2)) % 3;
			Require((expected == 0 ? pixel.red() : expected == 1 ? pixel.green() : pixel.blue()) > 240, "Seek selected the wrong video frame");
		}
		path = QString::fromLocal8Bit(argv[1]) + "\\silent.mov";
		MakeFixture(path, false);
		CppProject::Video silent(path);
		Require(silent.valid && !silent.hasAudio && silent.FrameAt(0), "Silent video");
		CppProject::Video missing(path + ".missing");
		Require(!missing.valid && !missing.error.isEmpty(), "Missing video must fail explicitly");
		std::cout << "PASS: spatial attenuation and video metadata, forward/reverse seeking, frame boundaries, end clamping and silent/missing files\n";
		return 0;
	}
	catch (const std::exception& error)
	{
		std::cerr << error.what() << '\n';
		return 1;
	}
}
