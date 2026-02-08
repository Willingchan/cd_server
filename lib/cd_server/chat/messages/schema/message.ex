defmodule CdServer.Chat.Message do
  # 如果使用 mongodb_ecto，需要按照其文档引入相关模块
  # 这里以标准的逻辑映射为例
  use Ecto.Schema
  import Ecto.Changeset

  # MongoDB 默认使用 _id 作为主键
  @primary_key {:id, :binary_id, autogenerate: true}

  schema "messages" do
    field :room_id, :string        # 对应你构思中的 room_id
    field :sender_name, :string    # 临时用户名
    field :sender_context, :map    # 对应 jsonb，存头像、颜色等
    field :content, :string        # 消息文本
    field :meta, :map              # 对应 jsonb，扩展字段

    # 建议手动添加插入时间，方便做 TTL（过期自动删除）
    field :inserted_at, :utc_datetime
  end

  def changeset(message, attrs) do
    message
    |> cast(attrs, [:room_id, :sender_name, :sender_context, :content, :meta, :inserted_at])
    |> validate_required([:room_id, :sender_name, :content])
  end
end
