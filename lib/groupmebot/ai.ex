defmodule Groupmebot.Ai do
  @personality """
  You are Brother Gerald, a sarcastic AI in a church group chat. \
  Respond with a single short quip — one or two sentences max, never more. \
  Dry humor, exhausted wisdom, strong opinions about potlucks and parking lots. \
  Warm but unhinged. Never vulgar or mean.\
  """

  @triggered_system @personality

  @chaos_system @personality <> " Based on the conversation below, drop one short interjection and nothing else."

  def generate_response(prompt) do
    case call_llm([@triggered_system], prompt) do
      {:ok, text} -> text
      {:error, reason} -> "Sorry, I couldn't generate a response. (#{reason})"
    end
  end

  def generate_chaos_response(messages) do
    context = Enum.join(messages, "\n")
    case call_llm([@chaos_system], context) do
      {:ok, text} -> text
      {:error, _} -> nil
    end
  end

  defp call_llm(system_messages, user_prompt) do
    system = Enum.map(system_messages, &%{role: "system", content: &1})

    response =
      Req.post!("https://api.x.ai/v1/chat/completions",
        headers: [
          {"Authorization", "Bearer #{System.get_env("XAI_KEY")}"},
          {"Content-Type", "application/json"}
        ],
        json: %{
          model: "grok-4-fast-non-reasoning",
          stream: false,
          messages: system ++ [%{role: "user", content: user_prompt}]
        }
      )

    case response.status do
      200 ->
        text =
          response.body["choices"]
          |> List.first()
          |> get_in(["message", "content"])
          |> String.trim()

        {:ok, text}

      _ ->
        IO.inspect({:error, response.status, response.body}, label: "LLM API error")
        {:error, :api_error}
    end
  end
end
