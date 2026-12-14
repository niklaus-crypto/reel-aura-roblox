local r=require("@lune/roblox")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local d=r.deserializePlace(fs.readFile("ReelAura7/ReelAura.rbxl"))
local path="shared/downloads/ReelAura_Latest.rbxlx"
local function show(p)
 local t={}
 for _,v in p:GetChildren() do t[v.Name]=(t[v.Name] or 0)+1 end
 local a={}
 for k,v in t do table.insert(a,k..(v>1 and " x"..v or "")) end
 table.sort(a)
 print(p.Name,table.concat(a,", "))
end
for _,p in {d.Workspace,d.Workspace.Harbour,d.Workspace.Harbour.Plots.Plot1,d.ReplicatedStorage,d.ReplicatedStorage.Icons,d.ServerScriptService,d.ServerStorage,d.StarterGui,d.StarterPlayer.StarterPlayerScripts,d.Lighting} do show(p) end
if not fs.isFile(path) then fs.writeFile(path,r.serializePlace(d,true)) end
local x=r.deserializePlace(fs.readFile(path))
local n,s,j=0,0,0
local tree={}
local function compare(a,b,level)
 assert(a.Name==b.Name and a.ClassName==b.ClassName,a.Name)
 table.insert(tree,string.rep("  ",level)..a.Name.." ["..a.ClassName.."]")
 if a:IsA("BasePart") then assert(a.CFrame==b.CFrame and a.Size==b.Size) if a:IsDescendantOf(d.Workspace) then n+=1 end end
 if a:IsA("Motor6D") then assert(b.Part0 and b.Part1) j+=1 end
 if a:IsA("LuaSourceContainer") then
 local ext=a.ClassName=="LocalScript" and ".client" or a.ClassName=="Script" and ".server" or ""
 assert(a.Source==b.Source and b.Source==fs.readFile("ReelAura7/src/"..b.Name..ext..".luau")) luau.load(b.Source) s+=1 end
 local c,e=a:GetChildren(),b:GetChildren()
 assert(#c==#e)
 for i,v in c do compare(v,e[i],level+1) end
end
compare(d,x,0)
fs.writeFile("Handoff/Explorer.txt",table.concat(tree,"\n"))
print("PASS XML round trip",#tree,"objects",n,"workspace parts",s,"scripts",j,"joints")
