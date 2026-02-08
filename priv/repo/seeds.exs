# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     CdServer.Repo.insert!(%CdServer.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias CdServer.Repo
alias CdServer.Chat.Room

room = Repo.get_by(Room, slug: "1")
unless room do
  Repo.insert!(%Room{
    slug: "1",
    title: "默认聊天室"
  })
end
