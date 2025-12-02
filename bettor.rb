class Bettor
  attr_reader :money

  def initialize
    @money = 100
  end

  # eventually change this to prompt
  def bet!(amount:)
    @money -= amount
  end

  def collect(amount:)
    @money += amount
  end
end
