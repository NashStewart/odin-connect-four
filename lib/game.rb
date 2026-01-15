# frozen_string_literal: true

require_relative '../lib/board'
require_relative '../lib/display'
require_relative '../lib/game_piece'

class Game
  def initialize
    @board = Board.new
    @display = Display.new(@board.cells)
    @red = GamePiece.new(value = 'RED')
    @blue = GamePiece.new(value = 'BLUE')
    @current_player_piece = @red
  end

  def play
    winner = false
    column = ''

    until winner
      @display.show_board
      column = column_from_player
      return if column == 'q'
      next unless !@board.cells[column].nil? && @board.cells[column].last.nil?

      @board.update_column(column, @current_player_piece)

      winner = @current_player_piece if @board.match?(@current_player_piece)
      @current_player_piece = @current_player_piece == @red ? @blue : @red
      column = ''
    end

    message = " \n#{winner.value} WINS!"
    message_colorized = winner == @red ? message.colorize(:red) : message.colorize(:blue)
    @display.show_board
    puts(message_colorized)
  end

  def prompt_turn
    value = @current_player_piece.value
    color = value == @red.value ? value.colorize(:red) : value.colorize(:blue) 

    puts <<~HEREDOC
      - (q)uit
      
      #{color}, select column:
    HEREDOC
  end

  def column_from_player
    valid_inputs = ['1', '2', '3', '4', '5', '6', '7']
    input = ''

    while input == ''
      prompt_turn
      input = gets.chomp
      return input if input == 'q'
      
      input == '' unless valid_inputs.include?(input)
    end

    input.to_i - 1
  end
end
