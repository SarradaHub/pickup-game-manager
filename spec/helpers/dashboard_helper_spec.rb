require "rails_helper"

RSpec.describe(DashboardHelper, type: :helper) do
  describe "#calculate_bar_height" do
    context "with normal values" do
      it "calculates percentage correctly" do
        expect(helper.calculate_bar_height(50, 100)).to(eq(50.0))
      end

      it "rounds to 1 decimal place" do
        expect(helper.calculate_bar_height(33, 100)).to(eq(33.0))
        expect(helper.calculate_bar_height(33.333, 100)).to(eq(33.3))
      end

      it "handles values less than total" do
        expect(helper.calculate_bar_height(25, 100)).to(eq(25.0))
      end

      it "handles values equal to total" do
        expect(helper.calculate_bar_height(100, 100)).to(eq(100.0))
      end
    end

    context "with edge cases" do
      it "returns 0 when total is zero" do
        expect(helper.calculate_bar_height(50, 0)).to(eq(0))
      end

      it "caps at 100% when value exceeds total" do
        expect(helper.calculate_bar_height(150, 100)).to(eq(100.0))
      end

      it "handles zero value" do
        expect(helper.calculate_bar_height(0, 100)).to(eq(0.0))
      end

      it "handles negative values (results in negative percentage)" do
        # The method doesn't clamp negative values, it just calculates the percentage
        expect(helper.calculate_bar_height(-10, 100)).to(eq(-10.0))
      end

      it "handles very large values" do
        expect(helper.calculate_bar_height(1000, 100)).to(eq(100.0))
      end

      it "handles decimal values" do
        expect(helper.calculate_bar_height(33.5, 100)).to(eq(33.5))
      end

      it "handles string values that can be converted to numbers" do
        # The method calls .to_f on values, but .zero? on total requires a numeric
        # This will raise an error if total is a string, so we test with numeric strings for value only
        expect(helper.calculate_bar_height("50.0", 100)).to(eq(50.0))
      end
    end
  end

  describe "#currency_with_color" do
    let(:node) { ->(html) { Nokogiri::HTML.fragment(html).at_css("span") } }

    it "pinta valor positivo e zero de verde, no formato do app" do
      positive = node.call(helper.currency_with_color(100.5))
      zero = node.call(helper.currency_with_color(0))

      expect(positive.text).to(eq("R$ 100,50"))
      expect(positive["class"].split).to(include("text-emerald-700"))
      expect(zero.text).to(eq("R$ 0,00"))
      expect(zero["class"].split).to(include("text-emerald-700"))
    end

    it "pinta valor negativo de vermelho, com o sinal antes do R$" do
      span = node.call(helper.currency_with_color(-50.75))

      expect(span.text).to(eq("-R$ 50,75"))
      expect(span["class"].split).to(include("text-red-700"))
    end

    it "formata valores grandes e centavos" do
      expect(node.call(helper.currency_with_color(1_000_000)).text).to(eq("R$ 1.000.000,00"))
      expect(node.call(helper.currency_with_color(0.01)).text).to(eq("R$ 0,01"))
    end

    it "envolve o valor em um span" do
      expect(helper.currency_with_color(100)).to(match(/<span[^>]*>.*<\/span>/))
    end
  end
end
