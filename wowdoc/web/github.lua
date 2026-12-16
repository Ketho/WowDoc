--[[
sudo apt update
sudo apt install gh
gh auth login
]]
local https = require("ssl.https")
local ltn12 = require("ltn12")
local cjson = require("cjson")
local system = require("wowdoc.util.system")
local log = require("wowdoc.util.log")
local m = {}

local GITHUB_TOKEN

function m:GitHubHttpsRequest(url)
	-- apparently need to trim newlines or it sometimes returns HTTP 400/403
	GITHUB_TOKEN = GITHUB_TOKEN or system:RunCommand("gh auth token"):gsub("\n", "")
	local headers = {
		["Authorization"] = string.format("Bearer %s", GITHUB_TOKEN),
		["User-Agent"] = "WowDoc"
	}
	local body = {}
	local _, code = https.request{
		url = url,
		headers = headers,
		sink = ltn12.sink.table(body)
	}
	if code ~= 200 then
		error(string.format("HTTP %s, url: %s", code, url))
	end
	local res = table.concat(body)
	local data = cjson.decode(res)
	return data
end

function m:GetCommitMessage(repo, tag)
	local commits_url = string.format("https://api.github.com/repos/%s/commits/%s", repo, tag)
	local data = self:GitHubHttpsRequest(commits_url)
	return data.commit.message
end

function m:GetGithubTagLink(repo, tag)
	local version = self:GetCommitMessage(repo, tag)
	if version then
		local URL_TAG = "https://github.com/%s/archive/refs/tags/%s.zip"
		return URL_TAG:format(repo, tag), version
	else
		log.failure(string.format("Error %s for %s", version, tag))
	end
end

return m
