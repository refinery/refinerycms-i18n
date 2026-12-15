require "spec_helper"

describe "Routing with the locale filter" do
  # Echoes the path it was given, so each spec can see what the router passed on.
  let(:echo) do
    lambda do |env|
      [200, { "content-type" => "text/plain" }, ["#{env['SCRIPT_NAME']}|#{env['PATH_INFO']}"]]
    end
  end

  let(:routes) do
    app = echo
    ActionDispatch::Routing::RouteSet.new.tap do |set|
      set.draw do
        filter :refinery_locales
        mount app => "/mounted"
        get "/page" => app
      end
    end
  end

  def call(path)
    routes.call(Rack::MockRequest.env_for(path)).last.join
  end

  before { allow(Refinery::I18n).to receive(:url_filter_enabled?).and_return(true) }

  it "passes a mounted app the path after its mount point" do
    expect(call("/mounted/assets/app.js")).to eq("/mounted|/assets/app.js")
  end

  it "passes a mounted app the path after its mount point under a locale" do
    locale = Refinery::I18n.locales.keys.first

    expect(call("/#{locale}/mounted/assets/app.js")).to eq("/mounted|/assets/app.js")
  end

  it "passes other routes the original path" do
    expect(call("/page")).to eq("|/page")
  end
end
