mkdir -p ./data/audio

podcast-archiver --dir ./data/audio \
  --filename-template "{show.title}/{episode.published_time:%Y-%m-%d} - {episode.title}.{ext}" \
  --feed 1154105909