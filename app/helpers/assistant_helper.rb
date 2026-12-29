module AssistantHelper
  # The number each citation id shows as, in the order it appears in the answer.
  def citation_numbers(answer)
    answer["citations"].to_a.reject { _1["level"].nil? }.each_with_index.to_h { [ _1["id"], _2 + 1 ] }
  end
end
