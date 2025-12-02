# frozen_string_literal: true

# Note ---
# Considered a State Machine, either making my own simple one or using
# https://github.com/state-machines/state_machines (which seems neat)
# but a simple Enumerator should suffice

# a representation of a playing card
class Card
  attr_reader :suit, :symbol, :rank, :value

  def initialize(suit:, rank:)
    @suit = suit
    @symbol = parse_suit!(suit:)
    @rank = rank
    @value = parse_rank!(rank:)
    @enum = %i[in_shoe in_play in_discard].to_enum
  end

  def next_state!
    @enum.next
  end

  def state
    @enum.peek
  end

  def to_s
    "|#{rank[0]} #{symbol}|"
  end

  private

  def parse_suit!(suit:)
    case suit
    when "Hearts"
      "♥"
    when "Diamonds"
      "♦"
    when "Clubs"
      "♣"
    when "Spades"
      "♠"
    else
      raise "Invalid Suit"
    end
  end

  def parse_rank!(rank:)
    case rank
    when "Ace"
      1
    when "King", "Queen", "Jack", "10"
      0
    else
      rank.to_i
    end
  end
end