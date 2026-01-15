# frozen_string_literal: true

require 'colorize'

class Display
  def initialize(board_cells)
    @board_cells = board_cells
  end

  def show_board
    puts("\e[2J\e[f")
    puts(" 1 2 3 4 5 6 7".colorize(:yellow))

    (0..@board_cells.first.size - 1).reverse_each do |row|
      row_string = ''
      
      (0..@board_cells.size - 1).each do |column| 
        cell = @board_cells[column][row]
        row_string += cell.nil? ? " ▀" : " #{colorized_symbol(cell)}"
      end

      puts "#{row_string}"
    end

    puts(" 1 2 3 4 5 6 7".colorize(:yellow))
  end

  def colorized_symbol(game_piece)
    symbol = game_piece.symbol
    game_piece.value == 'RED' ? symbol.colorize(:red) : symbol.colorize(:blue)
  end
end
