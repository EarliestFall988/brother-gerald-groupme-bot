defmodule Groupmebot.ChatBuffer do
  use GenServer

  @max_messages 15
  @cooldown_ms 30_000

  def start_link(_), do: GenServer.start_link(__MODULE__, %{messages: [], last_response: nil}, name: __MODULE__)

  def add_message(name, text) do
    GenServer.cast(__MODULE__, {:add, name, text})
  end

  def recent_messages do
    GenServer.call(__MODULE__, :recent)
  end

  def cooled_down? do
    GenServer.call(__MODULE__, :cooled_down)
  end

  def mark_responded do
    GenServer.cast(__MODULE__, :mark_responded)
  end

  @impl true
  def init(state), do: {:ok, state}

  @impl true
  def handle_cast({:add, name, text}, state) do
    messages = (state.messages ++ ["#{name}: #{text}"]) |> Enum.take(-@max_messages)
    {:noreply, %{state | messages: messages}}
  end

  def handle_cast(:mark_responded, state) do
    {:noreply, %{state | last_response: System.monotonic_time(:millisecond)}}
  end

  @impl true
  def handle_call(:recent, _from, state) do
    {:reply, state.messages, state}
  end

  def handle_call(:cooled_down, _from, %{last_response: nil} = state) do
    {:reply, true, state}
  end

  def handle_call(:cooled_down, _from, state) do
    elapsed = System.monotonic_time(:millisecond) - state.last_response
    {:reply, elapsed >= @cooldown_ms, state}
  end
end
