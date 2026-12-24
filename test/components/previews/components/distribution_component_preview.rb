module Components
  class DistributionComponentPreview < ViewComponent::Preview
    layout false

    Row = DistributionComponent::Row

    def default
      render DistributionComponent.new(title: "Cartas por clã", bar_label: "Proporção dos clãs na cripta", rows: [
        Row.new(label: "Ventrue", copies: 6, share: 60.0, tone: "deck-tone--1"),
        Row.new(label: "Brujah", copies: 3, share: 30.0, tone: "deck-tone--2"),
        Row.new(label: "Tremere", copies: 1, share: 10.0, tone: "deck-tone--3")
      ])
    end

    def empty
      render DistributionComponent.new(title: "Cartas por grupo", bar_label: "Proporção dos grupos", rows: [], empty: "Nenhuma")
    end
  end
end
