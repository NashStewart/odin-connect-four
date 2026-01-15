# frozen_string_literal: true

class GamePiece
  attr_reader :value, :symbol

  def initialize(value = 'RED', symbol = '▀')
    @value = value
    @symbol = symbol
  end
end
