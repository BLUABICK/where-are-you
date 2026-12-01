extends RefCounted
const Home = preload("res://scripts/novel/home_episode.gd")

static func render(app): Home.render(app)

static func act(app): Home.act(app, "call")

static func sync(app): Home.sync(app)

static func after_walk(app): Home.after_walk(app)
