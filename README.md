# tempo_map

A small Crystal library that converts between beats and seconds, also when the tempo changes in the middle of the music.

With one fixed tempo the sum is easy. Songs with a slower bridge or a faster last chorus are harder, because every part before a beat adds its own time. This library keeps the list of changes and does the sums in both directions.

## Install

Add this to `shard.yml` and run `shards install`:

```yaml
dependencies:
  tempo_map:
    github: mixbeatly/tempo-map-cr
```

## Use

```crystal
require "tempo_map"

map = TempoMap.new(120)
map.change(beat: 64, bpm: 90) # the bridge is slower

map.seconds_at(67) # => 34.0
map.beat_at(34)    # => 67.0
map.bpm_at(70)     # => 90.0
map.average_bpm(128) # about 102.86
```

### Delay times that follow the tempo

`delay_ms` takes a note size in beats and gives milliseconds at the tempo of a beat.

```crystal
map.delay_ms(0.75)           # => 375.0 (dotted eighth at 120 BPM)
map.delay_ms(0.75, beat: 64) # => 500.0 (the same note in the bridge)
```

## What it does not do

- Changes are sudden. A gradual ritardando has to be written as several small steps.
- It counts beats, not bars. For 4/4, bar n starts at beat (n - 1) * 4.
- It does not read audio. To get the numbers from a recording, find the main tempo with a [BPM detector](https://mixbeatly.com/bpm-detector/), then check the slower or faster part by hand with [tap tempo](https://mixbeatly.com/tap-tempo/).

## Tests

```
crystal spec
```

## About

MIT licence. Made by the team at [Mixbeatly](https://mixbeatly.com/), who build free music tools for the browser. Written with help from an AI assistant and tested before release.
