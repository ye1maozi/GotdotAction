class_name RewardOffers
extends RefCounted
# Offline desktop builds have no provider for optional rewarded offers.
signal ad_finished(place: StringName, rewarded: bool)


func can_show(_place: StringName) -> bool:
	return false


func left_today(_place: StringName) -> int:
	return 0


func show_ad(place: StringName) -> void:
	ad_finished.emit(place, false)
