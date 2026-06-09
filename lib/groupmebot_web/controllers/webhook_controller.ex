defmodule GroupmebotWeb.WebhookController do
  use GroupmebotWeb, :controller

  @trigger "!ask"
  @chaos_probability 0.10

  def receive(conn, params) do
    handle_message(params)
    send_resp(conn, 200, "")
  end

  defp handle_message(%{"sender_type" => "bot"}), do: :ok

  defp handle_message(%{"text" => text, "name" => name}) do
    Groupmebot.ChatBuffer.add_message(name, text)

    cond do
      String.starts_with?(text, @trigger) && name == "Taylor" ->
        prompt = String.trim_leading(text, @trigger) |> String.trim()
        response = Groupmebot.Ai.generate_response("#{name} asked: #{prompt}")
        send_bot_message(response)
        Groupmebot.ChatBuffer.mark_responded()

      :rand.uniform() < @chaos_probability && Groupmebot.ChatBuffer.cooled_down?() ->
        messages = Groupmebot.ChatBuffer.recent_messages()
        case Groupmebot.Ai.generate_chaos_response(messages) do
          nil -> :ok
          response ->
            send_bot_message(response)
            Groupmebot.ChatBuffer.mark_responded()
        end

      true ->
        :ok
    end
  end

  defp handle_message(_), do: :ok

  defp send_bot_message(text) do
    Req.post!("https://api.groupme.com/v3/bots/post",
      json: %{bot_id: System.get_env("GROUPME_BOT_ID"), text: text}
    )
  end
end
