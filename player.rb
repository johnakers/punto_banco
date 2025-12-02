class Player
  MODULO_10 = 10.freeze

  attr_reader :name, :money, :is_banker
  attr_accessor :cards

  def initialize(name: nil, is_banker: false, **options)
    @is_banker = is_banker
    @cards = []
  end

  def accept(card:)
    @cards << card
  end

  def discard!
    @cards = []
  end

  def cards_value
    @cards.sum(&:value) % MODULO_10
  end
end
