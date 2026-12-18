require "rails_helper"

RSpec.describe(UiHelper, type: :helper) do
  describe "#card_classes" do
    it "usa a superfície padrão do design system" do
      expect(helper.card_classes.split).to(include("bg-white", "rounded-xl", "border", "border-gray-200", "shadow-xs"))
    end

    it "acrescenta classes extras sem perder a superfície" do
      expect(helper.card_classes("text-center", nil).split).to(include("text-center", "bg-white"))
    end

    it "não usa gradiente nem sombra pesada" do
      expect(helper.card_classes).not_to(match(/gradient|shadow-(md|lg|xl)/))
    end
  end

  describe "#card_container" do
    it "renderiza o bloco dentro do cartão padrão e preserva atributos" do
      html = helper.card_container(id: "athlete_1", class: "mb-4") { "Conteúdo" }
      node = Nokogiri::HTML.fragment(html).at_css("div#athlete_1")

      expect(node.text).to(eq("Conteúdo"))
      expect(node["class"].split).to(include("bg-white", "rounded-xl", "mb-4"))
    end
  end

  describe "#page_header" do
    let(:node) { Nokogiri::HTML.fragment(html) }
    let(:html) { helper.page_header("Atletas", subtitle: "Todos os atletas") }

    it "renderiza um único h1 com a tipografia da spec" do
      expect(node.css("h1").size).to(eq(1))
      expect(node.at_css("h1")["class"].split)
        .to(include("text-2xl", "font-bold", "text-gray-900", "tracking-tight"))
    end

    it "renderiza o subtítulo em cinza discreto" do
      expect(node.at_css("p")["class"].split).to(include("text-sm", "text-gray-500"))
      expect(node.at_css("p").text).to(eq("Todos os atletas"))
    end

    it "omite subtítulo e ações quando não informados" do
      bare = Nokogiri::HTML.fragment(helper.page_header("Só título"))

      expect(bare.css("p")).to(be_empty)
      expect(bare.css("a")).to(be_empty)
    end

    it "coloca as ações à direita do título" do
      html = helper.page_header("Evento", actions: helper.link_to("Editar", "/x"))
      link = Nokogiri::HTML.fragment(html).at_css("a")

      expect(link.text).to(eq("Editar"))
      expect(link.parent["class"]).to(include("flex"))
    end

    it "permite remover o wrapper de coluna do grid" do
      header = Nokogiri::HTML.fragment(helper.page_header("Plano", wrapper: nil)).at_css("header")

      expect(header["class"]).to(be_nil)
    end
  end

  describe "#ui_link_to" do
    let(:link) { Nokogiri::HTML.fragment(helper.ui_link_to("Atletas", "/atletas", class: "text-sm")).at_css("a") }

    it "renderiza o link azul de navegação, sem fundo sólido" do
      classes = link["class"].split

      expect(classes).to(include("text-blue-600", "hover:text-blue-800", "hover:underline"))
      expect(classes.grep(/\Abg-/)).to(be_empty)
    end

    it "garante área de toque de 44px e preserva classes extras" do
      expect(link["class"].split).to(include("min-h-[44px]", "inline-flex", "items-center", "text-sm"))
    end

    it "permite link inline em texto corrido com touch: false" do
      inline = Nokogiri::HTML.fragment(helper.ui_link_to("x", "/x", touch: false)).at_css("a")

      expect(inline["class"]).not_to(include("min-h-[44px]"))
      expect(inline["touch"]).to(be_nil)
    end

    it "aceita bloco" do
      html = helper.ui_link_to("/atletas", aria: { label: "Lista" }) { "Ver" }
      anchor = Nokogiri::HTML.fragment(html).at_css("a")

      expect(anchor.text).to(eq("Ver"))
      expect(anchor["aria-label"]).to(eq("Lista"))
      expect(anchor["class"]).to(include("text-blue-600"))
    end
  end
end
