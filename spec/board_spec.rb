# frozen_string_literal: true

require_relative '../lib/board'
require_relative '../lib/game_piece'

describe Board do
  let(:red) { double(GamePiece) }
  let(:blue) { double(GamePiece) }

  before do
    allow(red).to receive(:value).and_return('RED')
    allow(blue).to receive(:value).and_return('BLUE')
  end

  describe '#update_column' do
    context 'when column is empty' do
      subject(:board) { described_class.new }

      it 'adds piece to column' do
        column = 3

        board.update_column(column, red)
        result = board.cells[column]

        expect(result).to eq([red, nil, nil, nil, nil, nil])
      end

      it 'does not update other columns' do
        adding_column = 3
        other_column = 4

        board.update_column(adding_column, red)
        result = board.cells[other_column]

        expect(result).to eq([nil, nil, nil, nil, nil, nil])
      end
    end

    context 'when column is full' do
      subject(:board) do
        described_class.new([
          Array.new(6, nil),
          Array.new(6, nil),
          Array.new(6, nil),
          [red, red, blue, red, blue, blue],
          Array.new(6, nil),
          Array.new(6, nil),
          Array.new(6, nil)
        ])
      end

      it 'does not add piece to column' do
        column = 3

        board.update_column(column, red)
        result = board.cells[column]

        expect(result).to eq([red, red, blue, red, blue, blue])
      end
    end

    context 'when column is partially full' do
      subject(:board) do
        described_class.new([
          Array.new(6, nil),
          Array.new(6, nil),
          Array.new(6, nil),
          [blue, red, nil, nil, nil, nil],
          Array.new(6, nil),
          Array.new(6, nil),
          Array.new(6, nil)
        ])
      end

      it 'adds piece to the next cell in line' do
        column = 3

        board.update_column(column, blue)
        third_cell_value = board.cells[column][2].value

        expect(third_cell_value).to eq(blue.value)
      end

      it 'maintains previous piece values' do
        column = 3

        board.update_column(column, blue)
        cells = board.cells[column]
        previous_piece_values = [cells[0].value, cells[1].value]

        expect(previous_piece_values).to eq([blue.value, red.value])
      end
    end
  end

  describe '#column_match?' do
    context 'when column is empty' do
      subject(:board) { described_class.new }

      it 'returns false' do
        result = board.column_match?(red)
        expect(result).to eq(false)
      end
    end

    context 'when column contains four matching pieces in a row' do
      subject(:board) do
        described_class.new([
          Array.new(6, nil),
          Array.new(6, nil),
          Array.new(6, nil),
          Array.new(6, nil),
          [red, red, red, red, nil, nil],
          Array.new(6, nil),
          Array.new(6, nil)
        ])
      end

      it 'returns true for matching piece' do
        result = board.column_match?(red)

        expect(result).to eq(true)
      end

      it 'returns false for non-matching piece' do
        result = board.column_match?(blue)

        expect(result).to eq(false)
      end
    end

    context 'when column contains four matching pieces not in a row' do
      subject(:board) do
        described_class.new([
          Array.new(6, nil),
          Array.new(6, nil),
          Array.new(6, nil),
          Array.new(6, nil),
          [red, blue, red, red, red, nil],
          Array.new(6, nil),
          Array.new(6, nil)
        ])
      end

      it 'returns false' do
        result = board.column_match?(red)

        expect(result).to eq(false)
      end
    end
  end

  describe '#row_match?' do
    context 'when row is empty' do
      subject(:board) { described_class.new }

      it 'returns false' do
        result = board.row_match?(red)

        expect(result).to eq(false)
      end
    end

    context 'when row contains four matching pieces in a row' do
      subject(:board) do
        described_class.new([
          Array.new(6, nil),
          Array.new(6, nil),
          [red, blue, red, blue, nil, nil],
          [blue, blue, red, red, nil, nil],
          [red, red, red, blue, nil, nil],
          [blue, red, red, blue, nil, nil],
          Array.new(6, nil)
        ])
      end

      it 'returns true for matching piece' do
        result = board.row_match?(red)

        expect(result).to eq(true)
      end

      it 'returns false for non-matching piece' do
        result = board.row_match?(blue)

        expect(result).to eq(false)
      end
    end

    context 'when row contains four matching pieces not in a row' do
      subject(:board) do
        described_class.new([
          [red, blue, red, blue, nil, nil],
          [blue, blue, blue, red, nil, nil],
          [red, red, red, blue, nil, nil],
          [blue, red, red, blue, nil, nil],
          [blue, red, red, blue, nil, nil],
          Array.new(6, nil),
          [red, blue, red, red, red, blue]
        ])
      end

      it 'returns false for matching piece' do
        result = board.row_match?(red)

        expect(result).to eq(false)
      end
    end
  end

  describe '#upward_left_match?' do
    context 'when there are four upward left matching pieces' do
      subject(:board) do
        described_class.new([
          Array.new(6, nil),
          Array.new(6, nil),
          [blue, blue, blue, red, nil, nil],
          [blue, blue, red, nil, nil, nil],
          [blue, red, nil, nil, nil, nil],
          [red, nil, nil, nil, nil, nil],
          Array.new(6, nil)
        ])
      end

      it 'returns true for matching piece' do
        result = board.upward_left_match?(red)

        expect(result).to eq(true)
      end

      it 'returns false for non-matching piece' do
        result = board.upward_left_match?(red)

        expect(result).to eq(true)
      end
    end

    context 'when there is not a upward left match' do
      subject(:board) do
        described_class.new([
          Array.new(6, nil),
          Array.new(6, nil),
          [blue, blue, blue, red, nil, nil],
          [blue, blue, red, nil, nil, nil],
          [blue, blue, nil, nil, nil, nil],
          [red, nil, nil, nil, nil, nil],
          Array.new(6, nil)
        ])
      end

      it 'returns false given piece' do
        result = board.upward_left_match?(red)

        expect(result).to eq(false)
      end
    end

    context 'when there is a upward left match in the bottom left corner' do
      subject(:board) do
        described_class.new([
          [blue, blue, blue, red, nil, nil],
          [blue, blue, red, nil, nil, nil],
          [blue, red, nil, nil, nil, nil],
          [red, nil, nil, nil, nil, nil],
          Array.new(6, nil),
          Array.new(6, nil),
          Array.new(6, nil)
        ])
      end

      it 'returns true for matching piece' do
        result = board.upward_left_match?(red)

        expect(result).to eq(true)
      end
    end

    context 'when there is a upward left match in the top right corner' do
      subject(:board) do
        described_class.new([
          Array.new(6, nil),
          Array.new(6, nil),
          Array.new(6, nil),
          [blue, blue, blue, red, blue, red],
          [blue, blue, blue, blue, red, nil],
          [blue, blue, red, red, nil, nil],
          [blue, blue, red, nil, nil, nil],
        ])
      end

      it 'returns true for matching piece' do
        result = board.upward_left_match?(red)

        expect(result).to eq(true)
      end
    end

    context 'when match does not touch an edge' do
      subject(:board) do
        described_class.new([
          Array.new(6, nil),
          Array.new(6, nil),
          [blue, blue, blue, blue, red, nil],
          [blue, blue, red, red, nil, nil],
          [blue, blue, red, nil, nil, nil],
          [blue, red, nil, nil, nil, nil],
          Array.new(6, nil),
        ])
      end

      it 'returns true for matching piece' do
        result = board.upward_left_match?(red)

        expect(result).to eq(true)
      end
    end
  end

  describe '#upward_right_match?' do
    context 'when there are four upward right matching pieces' do
      subject(:board) do
        described_class.new([
          Array.new(6, nil),
          Array.new(6, nil),
          [red, nil, nil, nil, nil, nil],
          [blue, red, nil, nil, nil, nil],
          [blue, blue, red, nil, nil, nil],
          [blue, blue, blue, red, nil, nil],
          Array.new(6, nil)
        ])
      end

      it 'returns true for matching piece' do
        result = board.upward_right_match?(red)

        expect(result).to eq(true)
      end

      it 'returns false for non-matching piece' do
        result = board.upward_right_match?(red)

        expect(result).to eq(true)
      end
    end

    context 'when there is not a upward right match' do
      subject(:board) do
        described_class.new([
          Array.new(6, nil),
          Array.new(6, nil),
          [red, nil, nil, nil, nil, nil],
          [blue, blue, nil, nil, nil, nil],
          [blue, blue, red, nil, nil, nil],
          [blue, blue, blue, red, nil, nil],
          Array.new(6, nil)
        ])
      end

      it 'returns false given piece' do
        result = board.upward_right_match?(red)

        expect(result).to eq(false)
      end
    end

    context 'when there is a upward right match in the upper left corner' do
      subject(:board) do
        described_class.new([
          [blue, blue, red, nil, nil, nil],
          [blue, red, blue, red, nil, nil],
          [blue, red, blue, red, red, nil],
          [red, blue, blue, blue, blue, red],
          Array.new(6, nil),
          Array.new(6, nil),
          Array.new(6, nil)
        ])
      end

      it 'returns true for matching piece' do
        result = board.upward_right_match?(red)

        expect(result).to eq(true)
      end
    end

    context 'when there is a upward right match in the bottom right corner' do
      subject(:board) do
        described_class.new([
          Array.new(6, nil),
          Array.new(6, nil),
          Array.new(6, nil),
          [red, nil, nil, nil, nil, nil],
          [blue, red, nil, nil, nil, nil],
          [blue, blue, red, nil, nil, nil],
          [blue, blue, blue, red, nil, nil],
        ])
      end

      it 'returns true for matching piece' do
        result = board.upward_right_match?(red)

        expect(result).to eq(true)
      end
    end

    context 'when match does not touch an edge' do
      subject(:board) do
        described_class.new([
          Array.new(6, nil),
          Array.new(6, nil),
          [blue, red, nil, nil, nil, nil],
          [blue, blue, red, nil, nil, nil],
          [blue, blue, red, red, nil, nil],
          [blue, blue, blue, blue, red, nil],
          Array.new(6, nil),
        ])
      end

      it 'returns true for matching piece' do
        result = board.upward_right_match?(red)

        expect(result).to eq(true)
      end
    end
  end
end
