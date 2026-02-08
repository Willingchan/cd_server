defmodule CdServerWeb.RoomChannel do
  use CdServerWeb, :channel
  # 引入你之前写的业务入口
  alias CdServer.Chat

  @doc """
  当客户端调用 socket.channel("room:lobby").join() 时触发
  """
  def join("room:" <> room_slug, _payload, socket) do
    # 1. 验证房间在 Postgres 中是否存在
    case Chat.get_room_by_slug(room_slug) do
      nil ->
        {:error, %{reason: "房间不存在"}}

      room ->
        # 2. 从 MongoDB 加载历史消息（可选，让房间不空荡）
        # messages = Chat.list_messages(room.id)

        # 3. 将房间 ID 存入 socket 状态中，方便后续 handle_in 使用
        {:ok, assign(socket, :room_id, room.id)}
    end
  end

  @doc """
  处理前端通过 push("shout", payload) 发来的消息
  """
  def handle_in("shout", %{"content" => content, "nickname" => nickname}, socket) do
    room_id = socket.assigns.room_id

    # 1. 广播给该话题下的所有人（包括发送者自己）
    # broadcast! 会调用 PubSub 将消息推送到所有订阅了该 room:xxx 的客户端
    broadcast!(socket, "new_msg", %{
      nickname: nickname,
      content: content,
      inserted_at: DateTime.utc_now()
    })

    # 2. 存入 MongoDB (异步执行，不阻塞广播速度)
    # Task.start 就像“发后即焚”，即便数据库写入慢，也不会卡住聊天
    Task.start(fn ->
      CdServer.Chat.send_message(room_id, nickname, content)
    end)

    {:noreply, socket}
  end
end
