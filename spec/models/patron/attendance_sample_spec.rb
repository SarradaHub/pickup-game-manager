require "rails_helper"

RSpec.describe(Patron::AttendanceSample) do
  it "returns nil when the patron database url is missing" do
    previous = ENV["PATRON_DATABASE_URL"]
    ENV.delete("PATRON_DATABASE_URL")

    expect(described_class.fetch).to(be_nil)
  ensure
    ENV["PATRON_DATABASE_URL"] = previous if previous
  end

  it "summarizes pelada counts" do
    expect(described_class.summarize(8, 158, [1, 2, 4])).to(eq(
      unique_players: 3,
      peladas: 8,
      presences: 158,
      average: 19.75,
      with_1: 1,
      with_at_least_2: 2,
      with_at_least_3: 1,
      with_at_least_4: 1,
    ))
    expect(described_class.summarize(0, 0, [])[:average]).to(eq(0))
  end

  it "reads a stubbed snapshot when the patron url is set" do
    previous = ENV["PATRON_DATABASE_URL"]
    ENV["PATRON_DATABASE_URL"] = "postgres://example"
    allow(Patron::ApplicationRecord).to(receive(:connect))
    allow(Patron::ApplicationRecord).to(receive(:disconnect))
    allow(described_class).to(receive(:snapshot).and_return([8, 158, [1, 2, 4]]))

    expect(described_class.fetch[:unique_players]).to(eq(3))
  ensure
    if previous
      ENV["PATRON_DATABASE_URL"] = previous
    else
      ENV.delete("PATRON_DATABASE_URL")
    end
  end

  it "opens and closes the patron connection" do
    previous = ENV["PATRON_DATABASE_URL"]
    ENV["PATRON_DATABASE_URL"] = "postgres://example"
    allow(Patron::ApplicationRecord).to(receive(:establish_connection))
    pool = instance_double(ActiveRecord::ConnectionAdapters::ConnectionPool)
    allow(pool).to(receive(:disconnect!).and_raise(StandardError.new("closed")))
    allow(Patron::ApplicationRecord).to(receive(:connection_pool).and_return(pool))

    Patron::ApplicationRecord.connect
    expect(Patron::ApplicationRecord.disconnect).to(be_nil)
  ensure
    if previous
      ENV["PATRON_DATABASE_URL"] = previous
    else
      ENV.delete("PATRON_DATABASE_URL")
    end
  end

  it "returns nil when the patron database is unreachable" do
    previous = ENV["PATRON_DATABASE_URL"]
    ENV["PATRON_DATABASE_URL"] = "postgres://example"
    allow(Patron::ApplicationRecord).to(receive(:connect).and_raise(ActiveRecord::ConnectionNotEstablished.new("down")))
    allow(Patron::ApplicationRecord).to(receive(:disconnect))

    expect(described_class.fetch).to(be_nil)
  ensure
    if previous
      ENV["PATRON_DATABASE_URL"] = previous
    else
      ENV.delete("PATRON_DATABASE_URL")
    end
  end
end
