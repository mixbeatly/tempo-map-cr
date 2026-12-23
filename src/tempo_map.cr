# Converts between beats and seconds for music whose tempo changes.
#
# With one fixed tempo the sum is easy: seconds = beats * 60 / bpm. Songs with a
# slower bridge or a faster last chorus need a list of changes. `TempoMap` keeps
# that list and does the sums in both directions.
#
# ```
# require "tempo_map"
#
# map = TempoMap.new(120)
# map.change(beat: 64, bpm: 90) # the bridge is slower
# map.seconds_at(64)            # => 32.0
# map.seconds_at(67)            # => 34.0
# map.beat_at(34)               # => 67.0
# ```
class TempoMap
  VERSION = "0.1.0"

  # One tempo change. The new tempo is used from *beat* onward.
  record Change, beat : Float64, bpm : Float64

  # All changes, sorted by beat. The first one is always at beat 0.
  getter changes : Array(Change)

  # Creates a map that starts at the given tempo.
  #
  # Raises `ArgumentError` if *bpm* is not greater than zero.
  def initialize(bpm : Number)
    check_bpm(bpm)
    @changes = [Change.new(0.0, bpm.to_f)]
  end

  # Sets a new tempo from *beat* onward. Changes can be added in any order. A
  # second change on the same beat replaces the first one.
  #
  # Raises `ArgumentError` if *beat* is negative or *bpm* is not greater than zero.
  def change(beat : Number, bpm : Number) : self
    raise ArgumentError.new("beat must not be negative") if beat < 0
    check_bpm(bpm)
    @changes.reject! { |c| c.beat == beat.to_f }
    @changes << Change.new(beat.to_f, bpm.to_f)
    @changes.sort_by!(&.beat)
    self
  end

  # Returns the tempo at a beat.
  def bpm_at(beat : Number) : Float64
    @changes.reverse_each { |c| return c.bpm if c.beat <= beat }
    @changes.first.bpm
  end

  # Returns the time in seconds at which *beat* is played.
  def seconds_at(beat : Number) : Float64
    total = 0.0
    @changes.each_with_index do |c, i|
      break if c.beat >= beat
      stop = @changes[i + 1]?.try(&.beat) || beat.to_f
      total += ({stop, beat.to_f}.min - c.beat) * 60 / c.bpm
    end
    total
  end

  # Returns the beat that is played at a time in seconds. This is the reverse of
  # `#seconds_at`.
  def beat_at(seconds : Number) : Float64
    left = seconds.to_f
    @changes.each_with_index do |c, i|
      if following = @changes[i + 1]?
        length = (following.beat - c.beat) * 60 / c.bpm
        if left >= length
          left -= length
          next
        end
      end
      return c.beat + left * c.bpm / 60
    end
    0.0
  end

  # Returns the length of one note in milliseconds at the tempo of *beat*. The
  # size is given in beats, so 0.5 is an eighth note and 0.75 a dotted eighth.
  # Use it to set a delay that follows the tempo.
  #
  # ```
  # TempoMap.new(120).delay_ms(0.75) # => 375.0
  # ```
  def delay_ms(size : Number, beat : Number = 0) : Float64
    size * 60_000 / bpm_at(beat)
  end

  # Returns the average tempo between the start and *beat*.
  #
  # Raises `ArgumentError` if *beat* is not greater than zero.
  def average_bpm(beat : Number) : Float64
    raise ArgumentError.new("beat must be greater than zero") unless beat > 0
    beat * 60 / seconds_at(beat)
  end

  private def check_bpm(bpm)
    raise ArgumentError.new("bpm must be greater than zero") unless bpm > 0
  end
end
