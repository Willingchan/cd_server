defmodule CdServer.Chat.Room do
  use Ecto.Schema
  import Ecto.Changeset

  # 必须显式设置主键为 :binary_id (对应 Postgres 的 UUID)
  # autogenerate: true 会让 Ecto 在插入前检查，如果没有 ID 则尝试获取
  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  @derive {JSON.Encoder, only: [:id, :slug, :title, :max_users, :is_private]}

  schema "rooms" do
    field :slug, :string
    field :title, :string
    field :max_users, :integer, default: 100
    field :is_private, :boolean, default: false

    # 匹配迁移中的微秒精度
    timestamps(type: :utc_datetime_usec)
  end

  @doc """
  用于创建和更新房间的变更集。
  """
  def changeset(room, attrs) do
    room
    |> cast(attrs, [:slug, :title, :max_users, :is_private])
    |> validate_required([:slug, :title])
    |> validate_number(:max_users, greater_than: 0)
    |> validate_length(:slug, min: 3)
    |> unique_constraint(:slug) # 捕捉数据库抛出的唯一索引冲突
  end
end
