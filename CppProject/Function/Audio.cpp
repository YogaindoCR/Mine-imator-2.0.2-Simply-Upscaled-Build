#include "Generated/Scripts.hpp"

#include "Asset/DataStructure.hpp"
#include "Asset/Sound.hpp"
#include "Asset/SpatialAudio.hpp"
#include "Asset/Sprite.hpp"
#include "Asset/Video.hpp"
#include "AppHandler.hpp"

#include <cmath>
#include <unordered_map>

namespace CppProject
{
	VecType SpatialAudioGains(obj_timeline* timeline)
	{
		obj_timeline* camera = ObjTypeOpt(obj_timeline, global::_app->timeline_camera);
		if (!camera)
			return VecType(0, 0);
		VecType offset = timeline->world_pos - camera->world_pos;
		RealType distance = offset.GetLength();
		RealType gain = SpatialAudioAttenuation(distance, timeline->audio_radius, timeline->audio_falloff);
		MatrixType matrix = camera->matrix;
		VecType right(matrix.Real(0), matrix.Real(1), matrix.Real(2));
		RealType pan = distance > 0 ? VecType::DotProduct(offset / distance, right.GetNormalized()) : 0;
		return VecType(gain, std::clamp(pan, -1.0, 1.0));
	}

	void tl_audio_spatial_update(Scope<obj_timeline> self, IntType index, RealType volume)
	{
		SoundInstance* instance = FindSoundInstance(index);
		if (!instance)
			return;
		obj_timeline* timeline = ObjType(obj_timeline, self->id);
		BoolType spatial = timeline->type == e_tl_type_SURFACE ? timeline->video_spatial : timeline->audio_spatial;
		VecType spatialValues = spatial ? SpatialAudioGains(timeline) : VecType(1, 0);
		instance->gain = volume;
		instance->spatialGain = spatialValues.x;
		instance->spatialPan = spatialValues.y;
		if (instance->spatial != spatial)
		{
			instance->spatial = spatial;
			if (instance->alSource)
			{
				ALfloat offset = 0;
				alGetSourcef(instance->alSource, AL_SEC_OFFSET, &offset);
				instance->position = offset;
				alSourceStop(instance->alSource);
				alDeleteSources(1, &instance->alSource);
				instance->alSource = 0;
			}
			if (!instance->paused)
				instance->Start();
		}
		instance->ApplySpatial();
	}

	struct PlaneVideo
	{
		IntType resourceTexture = 0;
		std::unique_ptr<Video> decoder;
	};
	static std::unordered_map<IntType, PlaneVideo> planeVideos;

	void plane_video_free(Scope<obj_timeline> self)
	{
		obj_timeline* timeline = ObjType(obj_timeline, self->id);
		if (timeline->video_sound_play_index)
			audio_stop_sound(timeline->video_sound_play_index);
		timeline->video_sound_play_index = null_;
		if (Sprite* sprite = FindSprite(timeline->video_texture))
			delete sprite;
		timeline->video_texture = null_;
		planeVideos.erase(timeline->id);
	}

	void res_load_video(Scope<obj_resource> self)
	{
		obj_resource* res = ObjType(obj_resource, self->id);
		res->ready = false;
		res->video_has_audio = false;
		res->video_duration = 0;
		if (res->sound_index)
			audio_free_buffer_sound(res->sound_index);
		res->sound_index = null_;
		res->sound_samples = 0;
		Video video((StringType(global::load_folder) + "/" + res->filename).QStr());
		if (!video.valid || !video.FrameAt(0) || !video.valid || video.image.isNull())
		{
			DEBUG("Video load failed: " + video.error);
			error("error/load_video");
			return;
		}
		Sprite* sprite = new Sprite(video.image, QPoint());
		sprite->useTexturePage = false;
		res->texture = sprite->id;
		res->video_duration = video.duration;
		res->video_has_audio = video.hasAudio;
		if (video.hasAudio)
			res_load_audio(self);
		else
			res->ready = true;
	}

	void plane_video_update(Scope<obj_timeline> self, IntType resourceId, BoolType temporaryPose)
	{
		obj_timeline* timeline = ObjType(obj_timeline, self->id);
		obj_resource* res = ObjTypeOpt(obj_resource, resourceId);
		if (!res || !res->is_video || !res->texture)
		{
			plane_video_free(self);
			return;
		}
		PlaneVideo& plane = planeVideos[timeline->id];
		if (!plane.decoder || plane.resourceTexture != res->texture)
		{
			plane_video_free(self);
			PlaneVideo& replacement = planeVideos[timeline->id];
			replacement.resourceTexture = res->texture;
			replacement.decoder = std::make_unique<Video>((StringType(res->load_directory) + "/" + res->filename).QStr());
			if (!replacement.decoder->valid)
			{
				DEBUG("Plane video load failed: " + replacement.decoder->error);
				error("error/load_video");
			}
		}
		Video& video = *planeVideos[timeline->id].decoder;
		if (!video.valid)
			return;
		RealType firstFrame = 0;
		if (List* frames = FindList(timeline->keyframe_list))
			if (!frames->vec.empty())
				if (obj_keyframe* first = ObjTypeOpt(obj_keyframe, frames->vec[0].value))
					firstFrame = first->position;
		RealType elapsed = (global::_app->timeline_marker - firstFrame) / global::_app->project_tempo;
		RealType seconds = timeline->video_start + std::max(0.0, elapsed);
		BoolType active = elapsed >= 0 && (timeline->video_loop || seconds < video.duration);
		seconds = std::max(0.0, seconds);
		if (timeline->video_loop)
			seconds = std::fmod(seconds, video.duration);
		if (video.FrameAt(seconds))
		{
			Sprite* sprite = FindSprite(timeline->video_texture);
			if (!sprite)
			{
				sprite = new Sprite(video.image, QPoint());
				sprite->useTexturePage = false;
				timeline->video_texture = sprite->id;
			}
			else
			{
				delete sprite->frames[0];
				sprite->frames[0] = new Sprite::Frame(video.image, false);
			}
		}
		if (!video.valid)
		{
			DEBUG("Plane video decode failed: " + video.error);
			error("error/load_video");
		}
		if (temporaryPose)
			return;
		BoolType playing = active && video.valid && !timeline->hide && timeline->value_inherit[e_value_VISIBLE] &&
			global::_app->timeline_playing && global::_app->window_busy != "timeline/marker" &&
			global::_app->window_state != "export_movie";
		if (!playing || !res->sound_index || !res->ready ||
			seconds >= (RealType)res->sound_samples / sample_rate_)
		{
			audio_stop_sound(timeline->video_sound_play_index);
			timeline->video_sound_play_index = null_;
			return;
		}
		if (!FindSoundInstance(timeline->video_sound_play_index))
		{
			timeline->video_sound_play_index = audio_play_sound(res->sound_index, 0, false);
			audio_pause_sound(timeline->video_sound_play_index);
			audio_sound_set_track_position(timeline->video_sound_play_index, seconds);
			tl_audio_spatial_update(self, timeline->video_sound_play_index, timeline->video_volume);
			audio_resume_sound(timeline->video_sound_play_index);
		}
		else
		{
			RealType position = audio_sound_get_track_position(timeline->video_sound_play_index);
			if (std::abs(position - seconds) > 0.1)
				audio_sound_set_track_position(timeline->video_sound_play_index, seconds);
			tl_audio_spatial_update(self, timeline->video_sound_play_index, timeline->video_volume);
		}
	}

	BoolType audio_is_ready(IntType index)
	{
		if (Sound* sound = FindSound(index))
			return sound->IsReady();
		
		return false;
	}

	void res_load_audio(ScopeAny self)
	{
		obj_resource* res = ObjType(obj_resource, self->id);
		StringType fname = StringType(global::load_folder) + "/" + res->filename;
		if (res->sound_index)
			delete FindSound(res->sound_index);

		res->sound_index = null_;
		res->sound_samples = 0;
		res->ready = false;

		if (!file_exists_lib(fname))
		{
			res->load_stage = "";
			return;
		}

		QString tmpFname = "";
		if (res->creator == global::_app->bench_settings && res->minecraft_hash != "")
			tmpFname = fname.QStr();

		// Queue file decode
		Sound* snd = new Sound;
		res->sound_index = snd->id;
		res->sound_max_sample = ArrType();
		res->sound_min_sample = ArrType();

		snd->LoadAsync(fname.QStr(), res->id, tmpFname);

		res->load_stage = "";
	}

	static BoolType IsDigit(QChar character)
	{
		return character >= QChar('0') && character <= QChar('9');
	}

	static IntType NaturalCompare(const QString& left, const QString& right)
	{
		int leftIndex = 0;
		int rightIndex = 0;

		while (leftIndex < left.size() && rightIndex < right.size())
		{
			QChar leftCharacter = left[leftIndex];
			QChar rightCharacter = right[rightIndex];

			if (IsDigit(leftCharacter) && IsDigit(rightCharacter))
			{
				int leftEnd = leftIndex;
				int rightEnd = rightIndex;
				
				while (leftEnd < left.size() && IsDigit(left[leftEnd]))
					leftEnd++;
				
				while (rightEnd < right.size() && IsDigit(right[rightEnd]))
					rightEnd++;

				int leftNumber = leftIndex;
				int rightNumber = rightIndex;
				
				while (leftNumber < leftEnd && left[leftNumber] == QChar('0'))
					leftNumber++;
				
				while (rightNumber < rightEnd && right[rightNumber] == QChar('0'))
					rightNumber++;

				int leftLength = leftEnd - leftNumber;
				int rightLength = rightEnd - rightNumber;
				
				if (leftLength != rightLength)
					return leftLength < rightLength ? -1 : 1;

				for (int i = 0; i < leftLength; i++)
					if (left[leftNumber + i] != right[rightNumber + i])
						return left[leftNumber + i] < right[rightNumber + i] ? -1 : 1;

				leftIndex = leftEnd;
				rightIndex = rightEnd;
				continue;
			}

			if (leftCharacter != rightCharacter)
				return leftCharacter < rightCharacter ? -1 : 1;

			leftIndex++;
			rightIndex++;
		}

		if (leftIndex < left.size())
			return 1;

		if (rightIndex < right.size())
			return -1;

		return 0;
	}

	void soundlist_sort(IntType listId)
	{
		List* list = FindList(listId);
		if (!list || list->vec.size() < 2)
			return;

		struct SoundSortRow
		{
			IntType index;
			QString name;
		};

		QVector<SoundSortRow> rows;
		rows.reserve(list->vec.size());
		for (int i = 0; i < list->vec.size(); i++)
			rows.append({ i, list->vec[i].value.Value(1).Str().QStr().toLower() });

		std::sort(rows.begin(), rows.end(), [](const SoundSortRow& left, const SoundSortRow& right)
			{
				IntType compare = NaturalCompare(left.name, right.name);
				return compare ? compare < 0 : left.index < right.index;
			});

		QVector<List::ListValue> sorted;
		sorted.reserve(list->vec.size());
		for (const SoundSortRow& row : rows)
			sorted.append(list->vec[row.index]);

		list->vec.swap(sorted);
	}
}
