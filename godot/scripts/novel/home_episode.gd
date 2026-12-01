extends RefCounted
## Compatibility API; production logic lives on AppShell/Controllers/Home.

static func render(app):
	app.home_controller.render(app)

static func act(app, action: String):
	app.home_controller.act(app, action)

static func sync(app):
	app.home_controller.sync(app)

static func after_walk(app):
	app.home_controller.after_walk(app)

static func skip(app):
	await app.home_controller.skip(app)
