-- Runs every spec. A spec missing from this list fails the run.
local fs = require("@lune/fs")
local process = require("@lune/process")
local harness = require("./harness")

local listed = {
	tier_spec = true,
	soldierpose_spec = true,
	cards_spec = true,
	inventory_spec = true,
	variant_spec = true,
	deck_spec = true,
	fusion_spec = true,
	dpr_spec = true,
	income_spec = true,
	savedata_spec = true,
	serialbatch_spec = true,
	requests_spec = true,
	market_spec = true,
	movestate_spec = true,
	speedlimit_spec = true,
	parry_spec = true,
	gunstance_spec = true,
	bodyposes_spec = true,
	damage_spec = true,
	weapon_spec = true,
	shots_spec = true,
	spread_spec = true,
	loadout_spec = true,
	recoil_spec = true,
	armpose_spec = true,
	armclip_spec = true,
	tracer_spec = true,
	hitmarker_spec = true,
	gunview_calls_spec = true,
	ability_spec = true,
	cardhand_spec = true,
	glyphdata_spec = true,
	typelayout_spec = true,
	menustate_spec = true,
	musicbars_spec = true,
	lightshaft_spec = true,
	gable_spec = true,
	bodypose_spec = true,
	outpostscale_spec = true,
	hudtext_spec = true,
	zones_spec = true,
	relay_spec = true,
	hex_spec = true,
	city_spec = true,
	modelfinish_spec = true,
	runner_spec = true,
	flyby_spec = true,
	settings_spec = true,
	panelmotion_spec = true,
	cardindex_spec = true,
	comments_spec = true,
	cardlayout_spec = true,
	cardlook_spec = true,
	cardmotion_spec = true,
	cardspin_spec = true,
	cardflourish_spec = true,
	loosen_spec = true,
	perflevel_spec = true,
	flicker_spec = true,
	radio_spec = true,
	legcycle_spec = true,
	shotkick_spec = true,
	codelines_spec = true,
	killrewards_spec = true,
	killfeed_spec = true,
	cardaim_spec = true,
	gundraw_spec = true,
	akreload_spec = true,
	skipburst_spec = true,
	cardtext_spec = true,
	auction_spec = true,
	cardart_spec = true,
	packs_spec = true,
	rebirth_spec = true,
	packtext_spec = true,
	packart_spec = true,
	pullmotion_spec = true,
	pullparticles_spec = true,
	killfx_spec = true,
	matchrules_spec = true,
	matchtext_spec = true,
	towerrules_spec = true,
}

require("./tier_spec")
require("./soldierpose_spec")
require("./cards_spec")
require("./cardlayout_spec")
require("./cardlook_spec")
require("./cardmotion_spec")
require("./cardspin_spec")
require("./cardflourish_spec")
require("./loosen_spec")
require("./perflevel_spec")
require("./flicker_spec")
require("./radio_spec")
require("./legcycle_spec")
require("./shotkick_spec")
require("./codelines_spec")
require("./killrewards_spec")
require("./killfeed_spec")
require("./cardaim_spec")
require("./gundraw_spec")
require("./akreload_spec")
require("./skipburst_spec")
require("./cardtext_spec")
require("./auction_spec")
require("./cardart_spec")
require("./packs_spec")
require("./rebirth_spec")
require("./packtext_spec")
require("./packart_spec")
require("./pullmotion_spec")
require("./pullparticles_spec")
require("./killfx_spec")
require("./inventory_spec")
require("./variant_spec")
require("./deck_spec")
require("./fusion_spec")
require("./dpr_spec")
require("./income_spec")
require("./savedata_spec")
require("./serialbatch_spec")
require("./requests_spec")
require("./market_spec")
require("./movestate_spec")
require("./speedlimit_spec")
require("./parry_spec")
require("./gunstance_spec")
require("./bodyposes_spec")
require("./damage_spec")
require("./weapon_spec")
require("./shots_spec")
require("./spread_spec")
require("./loadout_spec")
require("./recoil_spec")
require("./armpose_spec")
require("./armclip_spec")
require("./tracer_spec")
require("./hitmarker_spec")
require("./gunview_calls_spec")
require("./ability_spec")
require("./cardhand_spec")
require("./glyphdata_spec")
require("./typelayout_spec")
require("./menustate_spec")
require("./musicbars_spec")
require("./lightshaft_spec")
require("./gable_spec")
require("./bodypose_spec")
require("./outpostscale_spec")
require("./hudtext_spec")
require("./settings_spec")
require("./panelmotion_spec")
require("./cardindex_spec")
require("./comments_spec")
require("./zones_spec")
require("./relay_spec")
require("./hex_spec")
require("./city_spec")
require("./modelfinish_spec")
require("./runner_spec")
require("./flyby_spec")
require("./matchrules_spec")
require("./matchtext_spec")
require("./towerrules_spec")

local missing = 0
for _, name in fs.readDir("tests") do
	local spec = string.match(name, "^(.+_spec)%.luau$")
	if spec and not listed[spec] then
		print(`FAIL {name} is not listed in tests/run.luau`)
		missing += 1
	end
end

process.exit(if harness.report() + missing > 0 then 1 else 0)
