Scriptname LZC_CampfireAddonPlayerScript extends ReferenceAlias
{Wayfarer - Campfire Addon. On the player alias of the addon's start-game-enabled
quest: sneak-activating Wayfarer's camp fire opens Campfire's skill trees
there, through an invisible stand-in (LZC_CampfireSkillsProxy).}

Activator Property LZC_CampfireSkillsProxyActivator Auto
{The addon's invisible activator carrying LZC_CampfireSkillsProxy.}

Form[] Property OtherFirewood Auto
{Optional: more items that count as firewood for the camp fire, one for one
(other mods' wood).}

LZC_CampfireSkillsProxy proxy

Event OnInit()
	Register()
EndEvent

Event OnPlayerLoadGame()
	Register()
EndEvent

Function Register()
	ListAsCampfire()
	RegisterForModEvent("Wayfarer_FireSneakActivated", "OnFireSneakActivated")
	RegisterForModEvent("Wayfarer_CampPackedUp", "OnCampPackedUp")
	; Sneak-activating the fire opens the trees rather than cooking.
	LZC_CampsiteQuestScript camp = LZC_CampsiteQuestScript.Camp()
	If camp
		camp.FireSneakHandled = True
		; Campfire's dead wood and branches (and any others listed) light the fire too.
		camp.AddFirewood(CampfireForm(0x02E68E, 0x00096F)) ; _Camp_DeadwoodLog
		camp.AddFirewood(CampfireForm(0x02564C, 0x00083D)) ; _Camp_DeadwoodBranch
		Int i = 0
		While OtherFirewood && i < OtherFirewood.Length
			camp.AddFirewood(OtherFirewood[i])
			i += 1
		EndWhile
	EndIf
EndFunction

Event OnFireSneakActivated(Form akCampCentre)
	ObjectReference fire = akCampCentre as ObjectReference
	If !fire || !LZC_CampfireSkillsProxyActivator
		Return
	EndIf
	ListAsCampfire()
	RemoveProxy()
	proxy = fire.PlaceAtMe(LZC_CampfireSkillsProxyActivator) as LZC_CampfireSkillsProxy
	If proxy
		proxy.OpenTrees()
	EndIf
EndEvent

Event OnCampPackedUp(Form akCampCentre, Int aiFollowers)
	RemoveProxy()
EndEvent

; Campfire's tree pieces remove themselves unless a campfire from its list of
; campfires (_Camp_CampfireCampfires) is within 100 units: the stand-in's
; activator goes on that list.
Function ListAsCampfire()
	FormList campfires = CampfireForm(0x06BBE8, 0x000DC5) as FormList ; _Camp_CampfireCampfires
	If campfires && LZC_CampfireSkillsProxyActivator && !campfires.HasForm(LZC_CampfireSkillsProxyActivator)
		campfires.AddForm(LZC_CampfireSkillsProxyActivator)
	EndIf
EndFunction

Function RemoveProxy()
	If proxy
		proxy.TakeDown()
		proxy = None
	EndIf
EndFunction

; One of Campfire.esm's records, by its number in Campfire 2026's ESL build
; (which renumbers them) or in the regular build. The addon's esp points at none
; of Campfire's records, so one esp works with either build. The ESL number is
; tried first: no regular record has one, whereas a regular number, cut down to
; an ESL's range, can name some other record of the ESL build.
Form Function CampfireForm(Int regularId, Int eslId)
	Form found = Game.GetFormFromFile(eslId, "Campfire.esm")
	If !found
		found = Game.GetFormFromFile(regularId, "Campfire.esm")
	EndIf
	Return found
EndFunction
