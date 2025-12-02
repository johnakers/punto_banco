# frozen_string_literal: true

# libraries
require "json"

# gems
require "pry" # debugger

# files
require_relative "shoe"
require_relative "card"
require_relative "player"
require_relative "bettor"
require_relative "game"

# constants
NUMBER_OF_DECKS = 6.freeze

# setup shoe (move to Game)
shoe = Shoe.new
file_content = File.read("resources/deck.json")
deck_data = JSON.parse(file_content)

6.times do
  deck_data.each do |card|
    shoe.add(card: Card.new(suit: card["suit"], rank: card["rank"]))
  end
end

shoe.shuffle!

# setup players (move to Game)
players = [
  Player.new(name: "Player"),
  Player.new(name: "Banker", is_banker: true)
]

# setup bettor (move to Game)
bettor = Bettor.new

# setup game
game = Game.new(players:, shoe:, bettor:)
game.greet!
game.start!



binding.pry
