defmodule CdServerWeb.UserSocket do
  use Phoenix.Socket

  ## 路由设置
  # 当客户端说 "我要加入 room:xxx" 时，把它交给 RoomChannel 处理
  channel("room:*", CdServerWeb.RoomChannel)

  # 连接建立时的权限验证（暂不处理，直接允许连接）
  def connect(_params, socket, _connect_info) do
    {:ok, socket}
  end

  # 给连接一个标识符（匿名聊天室可以返回 nil）
  def id(_socket), do: nil
end
