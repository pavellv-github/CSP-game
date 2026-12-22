extends TestCase


func test_shared_theme_uses_palette() -> void:
	var theme := UiKit.shared_theme()
	assert_eq(UiKit.shared_theme(), theme)
	assert_eq(theme.get_color("font_color", "Label"), UiKit.TEXT)
	assert_eq(theme.get_color("font_hover_color", "Button"), UiKit.ACCENT)
	var disabled := theme.get_stylebox("disabled", "Button") as StyleBoxFlat
	assert_true(disabled != null)
	if disabled:
		assert_eq(disabled.bg_color, UiKit.BUTTON_DISABLED)
		assert_eq(disabled.border_color, UiKit.BUTTON)
