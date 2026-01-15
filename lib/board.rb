# frozen_string_literal: true

class Board
  attr_reader :cells

  def initialize(cells = Array.new(7) { Array.new(6) })
    @cells = cells
  end

  def update_column(column_number, game_piece)
    column = @cells[column_number]

    column.each_with_index do |value, index|
      if value.nil?
        column[index] = game_piece
        return
      end
    end
  end

  def match?(game_piece)
    (
      column_match?(game_piece) ||
      row_match?(game_piece) ||
      upward_left_match?(game_piece) ||
      upward_right_match?(game_piece)
    )
  end

  def column_match?(game_piece)
    @cells.each do |column|
      count = 0

      column.each do |cell|
        break if cell.nil?

        count = cell.value != game_piece.value ? 0 : count + 1

        return true if count == 4
      end
    end

    false
  end

  def row_match?(game_piece)
    (0..@cells.first.size - 1).each do |row|
      count = 0

      (0..@cells.size - 1).each do |column|
        cell = @cells[column][row]
        count = cell.nil? || cell.value != game_piece.value ? 0 : count + 1

        return true if count == 4
      end
    end

    false
  end

  def upward_left_match?(game_piece)
    (0..@cells.first.size - 4).each do |row|
      (3..@cells.size - 1).each do |column|
        count = 0

        (0..3).each do |index_modifier|
          cell = @cells[column - index_modifier][row + index_modifier]
          count = cell.nil? || cell.value != game_piece.value ? 0 : count + 1

          return true if count == 4
        end
      end
    end

    false
  end

  def upward_right_match?(game_piece)
    (0..@cells.first.size - 4).each do |row|
      (0..@cells.size - 4).each do |column|
        count = 0

        (0..3).each do |index_modifier|
          cell = @cells[column + index_modifier][row + index_modifier]
          count = cell.nil? || cell.value != game_piece.value ? 0 : count + 1

          return true if count == 4
        end
      end
    end

    false
  end
end

