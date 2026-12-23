require "spec"
require "../src/tempo_map"

describe TempoMap do
  it "handles one tempo" do
    map = TempoMap.new(120)
    map.seconds_at(0).should eq 0.0
    map.seconds_at(4).should eq 2.0
    map.beat_at(2).should eq 4.0
  end

  it "handles a slower bridge" do
    map = TempoMap.new(120).change(beat: 64, bpm: 90)
    map.seconds_at(64).should eq 32.0
    map.seconds_at(67).should eq 34.0
    map.beat_at(34).should eq 67.0
    map.beat_at(32).should eq 64.0
  end

  it "accepts changes in any order and replaces a change on the same beat" do
    a = TempoMap.new(100).change(32, 80).change(16, 120)
    a.changes.map(&.beat).should eq [0.0, 16.0, 32.0]
    a.change(16, 60)
    a.changes.size.should eq 3
    a.bpm_at(16).should eq 60.0
    a.bpm_at(15.9).should eq 100.0
  end

  it "goes to seconds and back" do
    map = TempoMap.new(97).change(12, 143.5).change(40, 61).change(41, 200)
    0.step(to: 80.0, by: 0.37) do |beat|
      map.beat_at(map.seconds_at(beat)).should be_close(beat, 1e-9)
    end
  end

  it "gives delay times" do
    map = TempoMap.new(120).change(8, 98)
    map.delay_ms(0.75).should eq 375.0
    map.delay_ms(1, beat: 8).should be_close(612.24, 0.01)
  end

  it "gives the average tempo" do
    TempoMap.new(120).change(60, 60).average_bpm(120).should eq 80.0
  end

  it "rejects impossible values" do
    expect_raises(ArgumentError) { TempoMap.new(0) }
    expect_raises(ArgumentError) { TempoMap.new(120).change(-1, 100) }
    expect_raises(ArgumentError) { TempoMap.new(120).average_bpm(0) }
  end
end
