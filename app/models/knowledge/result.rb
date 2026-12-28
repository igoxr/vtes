module Knowledge
  # What ImportRun#finish! reads.
  Result = Data.define(:counts) do
    def success? = true
    def full_messages = []
  end
end
