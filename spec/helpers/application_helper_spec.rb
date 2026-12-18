require "rails_helper"

RSpec.describe(ApplicationHelper, type: :helper) do
  describe "#format_brl_text" do
    it "formata em reais com milhar e vírgula decimal" do
      expect(helper.format_brl_text(1250)).to(eq("R$ 1.250,00"))
      expect(helper.format_brl_text(1_234_567.8)).to(eq("R$ 1.234.567,80"))
      expect(helper.format_brl_text(0)).to(eq("R$ 0,00"))
    end

    it "mantém o sinal em valores negativos" do
      expect(helper.format_brl_text(-3050)).to(eq("-R$ 3.050,00"))
    end

    it "aceita string e BigDecimal" do
      expect(helper.format_brl_text("45.5")).to(eq("R$ 45,50"))
      expect(helper.format_brl_text(BigDecimal("213"))).to(eq("R$ 213,00"))
    end

    it "devolve nil para valor ausente" do
      expect(helper.format_brl_text(nil)).to(be_nil)
    end
  end

  describe "#format_brl" do
    let(:node) { ->(html) { Nokogiri::HTML.fragment(html).at_css("span") } }

    it "usa algarismos tabulares e o texto formatado" do
      span = node.call(helper.format_brl(1250))

      expect(span.text).to(eq("R$ 1.250,00"))
      expect(span["class"].split).to(include("tabular-nums"))
    end

    it "pinta entrada de verde, saída de vermelho e total de cinza" do
      expect(node.call(helper.format_brl(10, tipo: :income))["class"].split).to(include("text-emerald-700"))
      expect(node.call(helper.format_brl(10, tipo: :expense))["class"].split).to(include("text-red-700"))
      expect(node.call(helper.format_brl(10))["class"].split).to(include("text-gray-900"))
    end

    it "usa o neutro quando o tipo é desconhecido e aceita classes extras" do
      span = node.call(helper.format_brl(10, tipo: :outro, class_name: "font-semibold"))

      expect(span["class"].split).to(include("text-gray-900", "font-semibold"))
    end
  end

  describe "#brl (planejamento)" do
    it "segue o mesmo formato do restante do app" do
      expect(helper.brl(240)).to(eq("R$ 240,00"))
      expect(helper.brl_or_dash(nil)).to(eq("—"))
    end
  end

  describe "#button_classes" do
    it "garante altura mínima de 44px em todos os tamanhos" do
      %i(sm base lg).each do |size|
        expect(helper.button_classes(size: size)).to(include("min-h-[44px]"))
      end
    end

    it "usa roxo só no primário e nunca azul em botões" do
      expect(helper.button_classes).to(include("bg-secondary-600", "text-white"))

      %i(secondary tertiary danger error).each do |variant|
        classes = helper.button_classes(variant: variant)
        expect(classes).not_to(match(/blue|secondary-/), "#{variant} usa cor reservada")
      end
    end

    it "volta ao primário para variantes desconhecidas" do
      expect(helper.button_classes(variant: :inexistente)).to(eq(helper.button_classes))
    end

    it "mostra o destrutivo como contorno vermelho, sem fundo sólido" do
      classes = helper.button_classes(variant: :danger)

      expect(classes).to(include("border-red-300", "text-red-700"))
      expect(classes).not_to(include("bg-red-600"))
    end

    it "trata variante nula como primária e tamanho nulo como base" do
      expect(helper.button_classes(variant: nil)).to(eq(helper.button_classes))
      expect(helper.button_classes(size: nil)).to(include("min-h-[44px]", "px-4", "py-2", "text-base"))
    end

    it "trata error como o mesmo contorno do danger" do
      expect(helper.button_classes(variant: :error)).to(eq(helper.button_classes(variant: :danger)))
    end

    it "mantém o tamanho pequeno e o grande" do
      expect(helper.button_classes(size: :sm)).to(include("px-3", "py-1.5", "text-sm"))
      expect(helper.button_classes(size: :lg)).to(include("px-6", "py-3", "text-lg"))
    end

    it "devolve uma string" do
      expect(helper.button_classes).to(be_a(String))
    end
  end
end
