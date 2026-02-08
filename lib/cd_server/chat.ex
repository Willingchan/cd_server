defmodule CdServer.Chat do
  @moduledoc """
  Chat 上下文。
  这里是前端 Channel 或 Controller 唯一需要交互的模块。
  """
  alias CdServer.Repo
  alias CdServer.Chat.Room
  alias CdServer.Chat.Message

  # ==========================================
  # Room 逻辑 (操作 PostgreSQL)
  # ==========================================

  def create_room(attrs \\ %{}) do
    %Room{}
    |> Room.changeset(attrs)
    |> Repo.insert()
  end

  # 添加这个函数
  def get_room_by_slug(slug) do
    # 临时逻辑：只要 slug 不为空，就认为房间存在，并返回一个带有 id 的 map
    # 这样你的 Channel 就能拿到 id 并继续运行
    if slug != "" do
      %{id: slug, name: "测试房间"}
    else
      nil
    end
  end

  # ==========================================
  # Message 逻辑 (操作 MongoDB)
  # ==========================================

  def send_message(room_id, nickname, content) do
    # 构造要存入 MongoDB 的 Map
    doc = %{
      "room_id" => room_id,
      "nickname" => nickname,
      "content" => content,
      "inserted_at" => DateTime.utc_now()
    }

    # 【关键修改】：使用 Mongo 模块，而不是 Repo 模块
    # :mongo 必须对应你在 application.ex 里起的名字
    case Mongo.insert_one(:mongo, "messages", doc) do
      {:ok, _result} ->
        :ok

      {:error, reason} ->
        IO.inspect(reason, label: "MongoDB 写入失败")
        {:error, reason}
    end
  end

  def list_messages(room_id, limit \\ 50) do
    # 这里写 MongoDB 的查询逻辑
    # Import Ecto.Query ...
    # from(m in Message, where: m.room_id == ^room_id, order_by: [desc: m.inserted_at], limit: ^limit)
  end
end
