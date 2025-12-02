class Game
  attr_reader :players, :shoe, :bettor, :current_bets, :played_cards

  NINE = 9.freeze

  # usage: TABLEAU[banker_score][player_score]
  TABLEAU = [
    [true, true, true, true, true, true, true, true, true, true], # Banker Total 0: Always true
    [true, true, true, true, true, true, true, true, true, true], # Banker Total 1: Always true
    [true, true, true, true, true, true, true, true, true, true], # Banker Total 2: Always true
    [true, true, true, true, true, true, true, true, false, true], # Banker Total 3: true unless Player's 3rd card is 8
    [false, false, true, true, true, true, true, true, false, false], # Banker Total 4: true if Player's 3rd card is 2-7
    [false, false, false, false, true, true, true, true, false, false], # Banker Total 5: true if Player's 3rd card is 4-7
    [false, false, false, false, false, false, true, true, false, false], # Banker Total 6: true if Player's 3rd card is 6-7
    [false, false, false, false, false, false, false, false, false, false], # Banker Total 7: Always false
    [false, false, false, false, false, false, false, false, false, false], # Banker Total 8 (Natural)
    [false, false, false, false, false, false, false, false, false, false]  # Banker Total 9 (Natural)
  ].freeze

  def initialize(players:, shoe:, bettor:)
    @players = players
    @shoe = shoe
    @bettor = bettor
    @current_bets = [] # move to bettor
    @played_cards = []
  end

  def prompt(message:)
    puts message
    gets.chomp
  end

  def greet!
    prompt(message: "Welcome to Punto Banco! You get 2X your bet back if you win! Press [ENTER] to continue...")
  end

  def start!
    if shoe.cards.length <= Shoe::CARD_LIMIT
      game_over!(reason: "Shoe is low on cards")
    elsif bettor.money <= 0
      game_over!(reason: "Bettor is out of money")
    end

    accept_bets!
    deal!
    deal_additional_cards!

    winner = determine_winner!
    @current_bets.last[:player_cards] = player.cards
    @current_bets.last[:banker_cards] = banker.cards
    choice = current_bets.last[:choice]

    puts "Player has #{player.cards_value}. Banker has #{banker.cards_value}."
    if winner
      @current_bets.last[:result] = winner
      if choice == winner
        bettor.collect(amount: current_bets.last[:amount] * 2) # FIXME: Real payout
        prompt(message: "You won! Press [ENTER] to continue.")
      else
        prompt(message: "You lost! Press [ENTER] to continue.")
      end
    else
      @current_bets.last[:result] = nil
      bettor.collect(amount: current_bets.last[:amount]) # ret
      prompt(message: "Its a push! Your bet has been returned to you. Press [ENTER] to continue.") # TODO
    end

    discard_cards!
    start!
  end

  def accept_bets!
    choice = prompt(message: "Bet on Player [1] or Banker [2]? Or press [3] for a log of your current hands").to_i
    accept_bets! if ![1, 2, 3].include?(choice)

    if choice == 3
      print_current_bets!
      accept_bets!
    end

    amount = prompt(message: "You have $#{bettor.money}. How much would you like to bet?").to_i
    bettor.bet!(amount:)

    @current_bets << {
      choice: players[choice - 1],
      amount: amount,
      result: nil,
      player_cards: [],
      banker_cards: []
    }
  end

  def deal!
    while !all_players_have_2_cards?
      players.each { |player| shoe.deal(player:, number_of_cards: 1) }
    end
  end

  def deal_additional_cards!
    if player.cards_value <= 5
      shoe.deal(player: player, number_of_cards: 1)
    end

    deal_banker_cards_based_on_tableau!
  end

  # NOTE: Banker 8 or 9 dealt is "natural" and stands, need to account for that
  def deal_banker_cards_based_on_tableau!
    if player.cards.length <= 2
      if player.cards_value <= 5
        shoe.deal(player: banker, number_of_cards: 1)
      end
    else
      draw = TABLEAU[banker.cards_value][player.cards_value]
      shoe.deal(player: banker, number_of_cards: 1) if draw
    end
  end

  # NOTE: account for naturals (8 and 9) and maybe payout more if winner
  def determine_winner!
    player_difference = NINE - player.cards_value
    banker_difference = NINE - banker.cards_value

    if player_difference == banker_difference
      nil
    elsif player_difference < banker_difference
      player
    elsif banker_difference < player_difference
      banker
    end
  end

  # NOTE: maybe a "restart" in the future?
  def game_over!(reason:)
    puts "Game over! #{reason}. Thanks for playing!"
    print_current_bets!
    exit(0)
  end

  def player
    @players.find { |player| player.is_banker == false }
  end

  def banker
    @players.find(&:is_banker)
  end

  def all_players_have_2_cards?
    players.all? do |player|
      player.cards.length == 2
    end
  end

  def discard_cards!
    players.each do |player|
      player.cards.each { |card| @played_cards << card }
      player.discard!
    end
  end

  def print_current_bets!
    puts "==="
    current_bets.each do |hand|
      choice = hand[:choice].is_banker ? "banker" : "player"
      actual = if hand[:result]
        if hand[:result].is_banker
          "banker"
        else
          "player"
        end
      else
        "push"
      end

      result = if actual == "push"
        "push"
      elsif actual == choice
        "win"
      else
        "loss"
      end

      puts "choice: #{choice}"
      puts "amount: #{hand[:amount]}"
      puts "result: #{result}"
      puts "player cards: #{hand[:player_cards].map(&:to_s).join(' ')}"
      puts "banker cards: #{hand[:banker_cards].map(&:to_s).join(' ')}"
      puts "---"
    end
    puts "==="
  end
end
