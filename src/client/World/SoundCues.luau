--!strict
-- StarterPlayerScripts.Client.World.SoundCues: plays a named sound cue (data/SoundCues) so each game event has its own identity.
-- SoundCues.Play(name) asks Shared/SoundPolicy (minimum interval, cap on simultaneous cues, pitch variation, ducking during a big
-- moment), scales the layers to the master ceiling, then starts each layer through Builder.playSoundShaped after its delay. Every
-- path ends in the UI SoundGroup, so the player's Sounds level (Prefs) and mute apply; with Sounds at 0 nothing is even started.
-- Stingers that duck the music bed (MusicDirector.Stinger) are separate and unchanged. Studio only: the Workspace attribute
-- DevCuePreview (a cue name) plays that cue once, then clears itself.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SoundPolicy = require(Shared:WaitForChild("SoundPolicy"))
local Data = Shared:WaitForChild("data")
local Sounds = require(Data:WaitForChild("Sounds"))
local SoundCuesData = require(Data:WaitForChild("SoundCues"))
local Builder = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Builder"))
local Prefs = require(script.Parent.Parent:WaitForChild("Prefs"))

local SoundCues = {}

local state = SoundPolicy.NewState()
local rng = Random.new()

-- Plays the cue `name`; answers whether it started. An unknown name or a silent player setting plays nothing.
function SoundCues.Play(name: string): boolean
	local cue = SoundCuesData.Cues[name]
	if cue == nil or not Prefs.SoundOn() then
		return false
	end
	local decision = SoundPolicy.Request(state, name, cue, SoundCuesData.Policy, os.clock(), rng:NextNumber())
	if not decision.play then
		return false
	end
	local gains = SoundPolicy.Gains(cue.layers, SoundCuesData.Policy.MasterCeiling)
	for index, layer in cue.layers do
		local id = SoundPolicy.ResolveId(Sounds, layer.sound)
		local speed = layer.speed * decision.speed
		local volume = gains[index] * decision.gain
		if layer.delay <= 0 then
			Builder.playSoundShaped(id, speed, volume)
		else
			task.delay(layer.delay, function()
				Builder.playSoundShaped(id, speed, volume)
			end)
		end
	end
	return true
end

if RunService:IsStudio() then
	Workspace:GetAttributeChangedSignal("DevCuePreview"):Connect(function()
		local name = Workspace:GetAttribute("DevCuePreview")
		if type(name) == "string" and name ~= "" then
			Workspace:SetAttribute("DevCuePreview", "")
			SoundCues.Play(name)
		end
	end)
end

return SoundCues
