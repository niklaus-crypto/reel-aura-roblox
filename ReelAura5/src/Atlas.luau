-- Shared, read-only design data. All prices are in whole Cash.
local A = {}
A.tiers = {"Common","Uncommon","Rare","Legendary","Mythic"}
A.colors = {"D3F4FF","65FAC0","72BDFF","FFD057","FF84B6"}
A.waters = {
    {"Sunbell Bay",0,1,1,"38CCC8"},
    {"Mango Shoals",25,2,3,"F39B63"},
    {"Iris Strait",100,3,8,"A096EC"},
    {"Glacier Sound",300,4,21,"72D7FA"},
    {"Midnight Rift",750,5,55,"49589C"},
}
A.list = {}
-- The index is the persistent catch ID. Kind is the server timing family, not a model.
local function species(name,kind,body,light,accent,trait,attack,turn,tilt)
    local i=#A.list+1
    local w,t=math.ceil(i/5),(i-1)%5+1
    local price=A.waters[w][4]*({1,2,4,9,20})[t]
    A.list[i]={id=i,name=name,kind=kind,palette={body,light,accent},trait=trait,
        attack=attack,turn=turn,tilt=tilt or 0,tier=t,water=w,rate=price*30,
        sale=price*75,aura=A.waters[w][2]+({0,0,5,15,35})[t]}
end
species("The Gulping Void","puff","2E5652","86A789","CDFF83","red lure","Vacuum lunge",25,-3)
species("Skeletal Leviathan","leviathan","4E3931","CABA8E","FF382E","horned skull","Rib breach",21,-4)
species("The Bait","shark","695444","A9825F","FFE282","dangling decoy","Decoy snap",153)
species("The Drifting Hangman","squid","578F9E","C3E7E9","F69FAD","trailing stingers","Stinger drop",23)
species("The Carrier","puff","804F53","BE8275","FFC486","brood sacs","Brood swell",22,-4)
species("Trench Stalker","crab","4B3B35","C3B397","FFFAE0","stilt legs","Skull pounce",68,-8)
species("The Blood Kraken","squid","382D46","8E2B39","FF3828","red suckers","Coil crush",55)
species("The False Light","puff","233E41","6C8770","FFDF4A","decoy lights","Flash rush",38)
species("Bone-Plated Reaper","shark","63413A","D4C49F","FFAD4B","bone armour","Plate rush",20,-4)
species("The Sunken Amalgam","squid","604343","C09955","8FDEEE","diving helmet","Helmet dive",60,-5)
species("The Weeping Siren","ray","4E5D69","C3B6AA","DBF2FF","ragged fins","Siren sweep",52)
species("Kelp Horror","squid","283D2C","859448","CBAC62","toothed flower","Kelp snare",77)
species("Flesh-Eater Isopod","crab","533C3B","906E63","FF642C","armour bands","Mandible snap",30,-8)
species("The Phantom","ray","258A92","75E7DE","BFFEF8","spectral wake","Ghost sweep",36)
species("Barnacle Behemoth","crab","494839","AD9760","FFA747","barnacle shell","Shell slam",27,-8)
species("Viperfish Goliath","shark","415465","90A5B0","D1F7FF","needle fangs","Viper dash",18)
species("The Swarm-Mind","squid","6B3942","AE7773","FFE1B8","watching eyes","Swarm drop",68,-3)
species("Depth Construct","crab","3F5556","AD6646","FF3021","submarine claws","Pincer lock",26,-7)
species("Coral Abomination","crab","5A5439","B3A471","FF6345","coral antlers","Reef smash",59,-7)
species("Eye of the Abyss","squid","56303F","DBAFA2","6EB4CE","giant iris","Hypnotic dive",84)
species("Abyssal Serpent","leviathan","17344D","627F8A","45E9FF","blue markings","Coil breach",158,-3)
species("The Devourer Worm","leviathan","513B40","997567","FFBB73","tooth spiral","Tunnel breach",36)
species("The Amorphous Blight","puff","5A2636","A7655F","FF8758","shifting anatomy","Mass surge",67,-5)
species("Shadow Shark","shark","1D2839","617081","F3F7FF","scarred gills","Shadow charge",18)
species("The Abyssal King","leviathan","25233A","C2A15D","FFF285","crown of bone","Royal breach",59,-5)
A.rods={{"Reed",0},{"Drift",140},{"Current",650},{"Tempest",2600},{"Zenith",8900}}
A.roles={Angler=90,Hunter=100,Creator=135}
A.relics={Prism=180,Shell=300}
A.promote=45
A.sponsor=25
-- Front windows for open, unclaimed plots. Never part of player inventory.
A.exhibits={
    {25,1,20,2},{14,12,3,22},{11,15,18,8},{21,5,6,4},{16,7,19,24}
}
A.galleryNames={"Coral Gallery","Sunset Gallery","Iris Gallery","Reef Gallery","Shell Gallery"}
function A.plate(d)
    return d.name.."\n"..A.tiers[d.tier].."   $"..d.rate.."/min"
end
A.limit=4
A.pods=8
A.plots=5
A.throw=1.94
A.sink=.86
A.reveal=1.26
A.encore=2.4
function A.depth(p)
    local level=1
    for i,w in ipairs(A.waters) do
        if p.aura>=w[2] and p.rod>=w[3] then level=i end
    end
    return level
end
function A.floorCost(f) return math.floor(60*3^(f-1)) end
function A.income(p)
    local sum=0
    for _,m in ipairs(p.bag) do
        if m.slot>0 then sum+=A.list[m.id].rate end
    end
    return sum
end
function A.wave(b,n)
    return b.start+(n-1)*b.period
end
function A.cursor(b,t)
    return 1-math.abs(((t-b.cast)/b.speed)%2-1)
end
return A
