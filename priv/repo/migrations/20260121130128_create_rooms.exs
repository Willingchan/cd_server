defmodule YourApp.Repo.Migrations.CreateRooms do
  use Ecto.Migration

  @moduledoc """
  创建 rooms 表的迁移。

  该表用于存储协作文档房间的信息，包括房间标识、标题、用户限制和隐私设置。
  """

  @doc """
  创建 rooms 表并添加唯一索引。

  表结构：
  - id: UUID 主键，使用 PostgreSQL 的 gen_random_uuid() 生成
  - slug: 房间的唯一标识符（URL 友好）
  - title: 房间显示标题
  - max_users: 房间最大用户数，默认 100
  - is_private: 是否为私有房间，默认 false
  - inserted_at/updated_at: 时间戳（微秒精度）
  """
  def change do
    create table(:rooms, primary_key: false) do
      # UUID 主键，使用 PostgreSQL 的 gen_random_uuid() 函数自动生成
      add :id, :uuid,
        primary_key: true,
        null: false,
        default: fragment("gen_random_uuid()")

      # 房间的唯一标识符（URL 友好），用于在 URL 中引用房间
      add :slug, :string, null: false

      # 房间的显示标题
      add :title, :string, null: false

      # 房间允许的最大同时在线用户数，默认 100
      add :max_users, :integer, null: false, default: 100

      # 是否为私有房间（需要邀请或密码才能加入），默认 false（公开）
      add :is_private, :boolean, null: false, default: false

      # 自动管理的时间戳（插入时间和更新时间），使用微秒精度
      timestamps(type: :utc_datetime_usec)
    end

    # 确保 slug 的唯一性，避免重复的房间标识符
    create unique_index(:rooms, [:slug])
  end
end
