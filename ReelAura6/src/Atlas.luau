-- Shared, read-only design data. All prices are in whole Cash.
local A = {}
A.tiers = {"Common","Uncommon","Rare","Legendary","Mythic","Secret","Eternal"}
A.colors = {"D3F4FF","65FAC0","72BDFF","FFD057","FF84B6","A492FF","FF743A"}
A.waters = {
    {"Sunbell Bay",0,1,1,"38CCC8"},
    {"Mango Shoals",25,2,3,"F39B63"},
    {"Iris Strait",100,3,8,"A096EC"},
    {"Glacier Sound",300,4,21,"72D7FA"},
    {"Midnight Rift",750,5,55,"49589C"},
}
A.list = {}
-- The index is the persistent catch ID. Kind is the server timing family, not a model.
-- Read across for rarity. Keep the saved species ID independent of rank.
A.pool={
    {1,4,3,5,2,26,34},
    {10,7,9,8,6,30,29},
    {15,13,14,12,11,28,31},
    {18,20,16,17,19,32,27},
    {24,21,22,23,25,33,35},
}
local function species(name,kind,body,light,accent,trait,attack,turn,tilt)
    local i=#A.list+1
    local w,t
    for level,ids in ipairs(A.pool) do
        local k=table.find(ids,i)
        if k then w,t=level,k break end
    end
    local price=A.waters[w][4]*({1,2,4,9,20,55,150})[t]
    A.list[i]={id=i,name=name,kind=kind,palette={body,light,accent},trait=trait,
        attack=attack,turn=turn,tilt=tilt or 0,tier=t,water=w,rate=price*30,
        sale=price*75,aura=A.waters[w][2]+({0,0,5,15,35,105,250})[t]}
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
species("The Drowned Pilgrim","crab","495D5B","A2B8AB","D5FFBF","clawed hands","Pier crawl",59,-6)
species("The Chasm Serpent","leviathan","274C46","B0C49D","7EFFE2","spiralling rib cage","Fault rupture",38,-4)
species("The String of Souls","squid","338D89","9BDFBF","DCFF90","hanging skulls","Soul harvest",32,6)
species("The Broodmother","squid","673338","D39B75","FFC03E","nested jaws","Hatchling storm",38,-6)
species("The Iron Maiden","shark","574348","B98648","84E7FF","brass diving bell","Anchor dive",27,-3)
species("The Reaping Shadow","crab","302D32","A49570","FFE3AD","bone scythes","Scissor ambush",60,-6)
species("The False Reef","crab","354E42","7D9366","B0FF86","living reef","Reef upheaval",27,-4)
species("The Void Goliath","shark","283440","727572","FF4E33","red eye clusters","Depth charge",32,-5)
species("The Bleeding Angler","puff","642631","AA5450","FF3628","crimson lantern","Blood moon",36,-6)
species("The Abyssal Deceiver","squid","432835","B06B69","98FFCC","living decoy","False sanctuary",78,0)
A.omens={[26]="Footsteps below",[27]="The fault opens",[28]="A choir in the deep",[29]="Something is hatching",
    [30]="The bell tolls",[31]="Scythes in the dark",[32]="The reef is breathing",[33]="The sea goes silent",
    [34]="The moon runs red",[35]="A survivor …?"}
A.mutations={
    {name="Glacier",tone="6CF2FF",base="3264BC",bonus=35,mult=1.6},
    {name="Magma",tone="FF882D",base="A02528",bonus=55,mult=1.9},
    {name="Venom",tone="CAFF3F",base="498936",bonus=75,mult=2.25},
    {name="Astral",tone="DF98FF",base="6927B2",bonus=110,mult=2.7},
    {name="Solar",tone="FFF5A1",base="FFAD1F",bonus=160,mult=3.25},
}
A.sizes={{"",1,0,1},{"Giant",1.24,25,1.35},{"Colossal",1.51,70,1.85}}
function A.look(m)
    local d=table.clone(A.list[m.id])
    local mutation=A.mutations[m.mut]
    local s=A.sizes[m.size or 1]
    d.size=m.size or 1
    d.mut=m.mut or 0
    d.mutation=mutation
    d.scale=s[2]
    d.variant=(s[1]~="" and s[1].." " or "")..(mutation and mutation.name.." " or "")
    d.title=d.variant~="" and (d.variant..d.name:gsub("^The ","")) or d.name
    local mult=(mutation and mutation.mult or 1)*s[4]
    d.rate=math.floor(d.rate*mult+.5)
    d.sale=math.floor(d.sale*mult+.5)
    d.aura+=s[3]+(mutation and mutation.bonus or 0)
    return d
end
function A.power(elapsed)
    return math.floor(100*(1-math.abs(1-(math.max(0,elapsed)/1.14)%2))+.5)
end
function A.rollDepth(ceiling,power,rng)
    -- A single bad current can stop the hook on any shelf.
    local depth=1
    local chance=520+425*power/100
    while depth<ceiling and rng(1,1000)<=chance do depth+=1 end
    return depth
end
function A.revealTime(d)
    return (d.tier==7 and 6.3 or d.tier==6 and 4.5 or 1.26)+(d.mut>0 and 1.34 or 0)+(d.scale>1 and .76 or 0)
end
A.rods={{"Reed",0},{"Drift",140},{"Current",650},{"Tempest",2600},{"Zenith",8900}}
A.roles={Angler=90,Hunter=100,Creator=135}
A.relics={Prism=180,Shell=300}
A.promote=45
A.sponsor=25
-- Front windows for open, unclaimed plots. Never part of player inventory.
A.exhibits={
    {35,27,28,31},{34,12,3,22},{11,29,30,8},{21,32,6,4},{33,7,19,25}
}
A.galleryNames={"Coral Gallery","Sunset Gallery","Iris Gallery","Reef Gallery","Shell Gallery"}
function A.plate(d)
    return (d.title or d.name).."\n"..A.tiers[d.tier].."   $"..d.rate.."/min"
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
        if m.slot>0 then sum+=A.look(m).rate end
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
