require "rails_helper"

RSpec.describe("Unificação visual", type: :request) do
  fixtures :transaction_categories, :athletes, :matches, :payments, :incomes, :expenses

  let(:event) do
    PlannedEvent.build_from(FinancialSetting.current, name: "Copa de março", date: Date.new(2027, 3, 20),
                                                      teams: 4, prize_tier: "medium").tap(&:save!)
  end
  let(:paths) do
    [
      "/", "/athletes", "/athletes/new", "/athletes/#{athletes(:john_doe).id}",
      "/athletes/#{athletes(:john_doe).id}/edit", "/matches", "/matches/new", "/payments", "/payments/new",
      "/incomes", "/incomes/new", "/expenses", "/expenses/new", "/devedores", "/planejamento",
      "/planejamento/configuracao/edit", "/planejamento/eventos/new", "/planejamento/eventos/#{event.id}",
      "/planejamento/eventos/#{event.id}/edit"
    ]
  end

  it "deixa cada página com um único h1 na tipografia padrão" do
    paths.each do |path|
      get path
      h1s = Nokogiri::HTML(response.body).css("h1")

      expect(h1s.size).to(eq(1), "#{path}: esperado 1 h1, obtido #{h1s.size}")
      expect(h1s.first["class"].split)
        .to(include("text-2xl", "font-bold", "text-gray-900", "tracking-tight"), "#{path}: h1 fora do padrão")
    end
  end

  it "não renderiza gradientes decorativos nem sombras pesadas" do
    paths.each do |path|
      get path
      classes = Nokogiri::HTML(response.body).css("[class]").pluck("class").join(" ")

      expect(classes).not_to(match(/bg-gradient|\bshadow-(md|lg|xl|2xl)\b|hover:shadow-(md|lg|xl)/),
                             "#{path} tem efeito pesado")
    end
  end

  it "usa o fundo e o texto do tema único no body" do
    get "/"

    expect(Nokogiri::HTML(response.body).at_css("body")["class"].split).to(include("bg-gray-50", "text-gray-900"))
  end

  it "usa o cartão padrão nas listas e nos detalhes sem duplicar bordas" do
    get "/athletes/#{athletes(:john_doe).id}"
    cards = Nokogiri::HTML(response.body).css("main .rounded-xl.border-gray-200.shadow-xs")

    expect(cards.size).to(eq(1))
  end
end
