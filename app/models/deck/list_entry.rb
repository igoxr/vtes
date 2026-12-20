class Deck
  # One line of a precon or TWDA list as the detail page reads it (LAY-22). `kind` is the section
  # ("crypt"/"library"); `card` is nil on a TWDA line that does not resolve (LAY-35).
  ListEntry = Data.define(:kind, :quantity, :card, :name, :types, :comment)
end
