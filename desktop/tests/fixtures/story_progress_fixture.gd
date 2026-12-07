extends RefCounted
static func definition() -> Dictionary:
	return {"id":"test.progress","version":1,"test_only":true,
		"chapters":[{"id":"test.progress.first","status":"approved","required":["test.progress.finish"]},{"id":"test.progress.last","status":"approved","required":["test.progress.end"]}],
		"scenes":[
			{"id":"test.progress.start","chapter":"test.progress.first","status":"approved","requires":[],"choices":["test.progress.left","test.progress.right"],"when":{}},
			{"id":"test.progress.optional","chapter":"test.progress.first","status":"approved","requires":["test.progress.start"],"choices":[],"when":{"test.progress.start":"test.progress.left"}},
			{"id":"test.progress.finish","chapter":"test.progress.first","status":"approved","requires":["test.progress.start"],"choices":[],"when":{}},
			{"id":"test.progress.end","chapter":"test.progress.last","status":"approved","requires":["test.progress.finish"],"choices":[],"when":{}}]}
