extends RefCounted
static func entries() -> Array:
	return [{"definition":preload("res://tests/fixtures/story_progress_fixture.gd").definition(),"routes":[
		{"kind":"investigation","key":"last_promise","scene":"test.progress.start","choice":"test.progress.left"},
		{"kind":"dialogue","key":"kael:kael_token","scene":"test.progress.optional","choice":""},
		{"kind":"evidence","key":"E05:E07","scene":"test.progress.finish","choice":""},
		{"kind":"record","key":"review","scene":"test.progress.end","choice":""}],
		"presentation":{"title":"테스트 이야기","scenes":{"test.progress.start":"일기 확인","test.progress.finish":"기록 검토","test.progress.end":"자료 재열람"},"objectives":{"test.progress.start":"일기를 확인하세요.","test.progress.finish":"기록을 검토하세요.","test.progress.end":"자료를 재열람하세요."}}}]
