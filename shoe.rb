# frozen_string_literal: true

# Shoe contains Cards
# -- Acts like a Queue
class Shoe
  CARD_LIMIT = 7.freeze

  attr_reader :cards

  def initialize(cards: [])
    @cards = cards
  end

  def shuffle!
    @cards.shuffle!
  end

  def add(card:)
    @cards << card
  end

  def deal(player:, number_of_cards:)
    number_of_cards.times do
      card = cards.shift
      card.next_state!
      role = player.is_banker ? "Banker" : "Player"
      puts "Dealing #{card.to_s} to #{role}"
      player.accept(card:)
    end
  end
end
