-- Labors as they used to be: set per dwarf, and a dwarf starts with only the
-- skilled work it can already do.
--
-- The new game hands labors out through work details, and any labor that no
-- work detail restricts is done by everybody. With this switched on for a
-- fort, work details are set aside (the same switch Dwarf Therapist's "Allow
-- labor changes" uses). Everyone can be left with the labors they have, or
-- every adult is given:
--
--   * the core labors, which need no skill, always on: hauling of every kind
--     (stone, wood, items, furniture, food, refuse, water, trade goods,
--     animals, burial), pushing and hauling vehicles, cleaning, pulling
--     levers, construction, construction removal, road building, recovering
--     the wounded and feeding patients and prisoners;
--   * each skilled labor in which it is at least a novice;
--   * and no other labor. A labor at which nobody in the fort is a novice
--     ends up with nobody: that is reported, so it can be given to someone.
--
-- Two special cases:
--
--   * mining, woodcutting and hunting each need a tool and exclude one
--     another, so a dwarf skilled in more than one gets the one it is best
--     at (hunting goes by the ambusher skill, as in Dwarf Therapist);
--   * a dwarf holding a hospital post (chief medical dwarf, doctor,
--     diagnostician, surgeon, bone doctor) keeps its medical labors as they
--     are, skilled or not, so that the hospital keeps working.
--
-- After that a dwarf's labors are changed only by you: in the old labor menu
-- (v, p, l on a dwarf; it is further down here and classic-controls shows it)
-- or in Dwarf Therapist. A newcomer, or a child coming of age, gets the same
-- defaults once.
--
-- DFHack has labor automation of its own (autolabor and labormanager, switched
-- with M on the work details page), which keeps re-assigning labors as the
-- fort's needs change. This is the plain alternative: defaults once, then
-- hands off. The two are not run together.
--
-- Usage:
--   classic-labors            say whether it is on for this fort
--   classic-labors preview    show what "on" / "apply" would change, and change nothing
--   classic-labors on         switch it on and give every adult the defaults
--   classic-labors keep       switch it on and leave everyone's labors as they are
--   classic-labors apply      give every adult the defaults again
--   classic-labors off        hand labors back to the work details
--
-- The setting is kept in the fort's save.

--@module = true

local gui = require('gui')
local widgets = require('gui.widgets')

local KEY = 'classic-labors'
local LABOR = df.unit_labor

-- always on. 76 is "construction removal", which DFHack's list has no name for
local CORE = {}
for _, labor in ipairs{
    LABOR.HAUL_STONE, LABOR.HAUL_WOOD, LABOR.HAUL_BODY, LABOR.HAUL_FOOD, LABOR.HAUL_REFUSE,
    LABOR.HAUL_ITEM, LABOR.HAUL_FURNITURE, LABOR.HAUL_ANIMALS, LABOR.HAUL_TRADE, LABOR.HAUL_WATER,
    LABOR.HANDLE_VEHICLES, LABOR.CLEAN, LABOR.PULL_LEVER, LABOR.BUILD_CONSTRUCTION, 76,
    LABOR.BUILD_ROAD, LABOR.RECOVER_WOUNDED, LABOR.FEED_WATER_CIVILIANS,
} do
    CORE[labor] = true
end

local TOOL_LABORS = {LABOR.MINE, LABOR.CUTWOOD, LABOR.HUNT}
local IS_TOOL = {}
for _, labor in ipairs(TOOL_LABORS) do IS_TOOL[labor] = true end

local MEDICAL = {}
for _, labor in ipairs{LABOR.DIAGNOSE, LABOR.SURGERY, LABOR.BONE_SETTING, LABOR.SUTURING, LABOR.DRESSING_WOUNDS} do
    MEDICAL[labor] = true
end

-- labor -> the skills that count for it
local SKILLS = {}
for skill in ipairs(df.job_skill) do
    local attrs = df.job_skill.attrs[skill]
    local labor = attrs and attrs.labor
    if labor and labor ~= LABOR.NONE and not CORE[labor] then
        SKILLS[labor] = SKILLS[labor] or {}
        table.insert(SKILLS[labor], skill)
    end
end
-- hunting is the ambusher's trade; the weapon skills also listed for it would
-- make a hunter of every marksdwarf
SKILLS[LABOR.HUNT] = {df.job_skill.SNEAK}

local NOVICE = 1    -- dabbling is 0

local function state()
    local data = dfhack.persistent.getSiteData(KEY, {})
    data.seen = data.seen or {}
    return data
end

local function save(data)
    dfhack.persistent.saveSiteData(KEY, data)
end

-- the fort's own grown-up people, long-term residents included
local function is_worker(unit)
    return (dfhack.units.isCitizen(unit) or dfhack.units.isResident(unit)) and dfhack.units.isAdult(unit)
end

-- a worker who is here (and not, say, away on a mission)
function can_work(unit)
    if not unit then return false end
    return dfhack.units.isActive(unit) and not dfhack.units.isDead(unit) and is_worker(unit)
end

local function adults()
    local list = {}
    for _, unit in ipairs(dfhack.units.getCitizens()) do
        if dfhack.units.isAdult(unit) then list[#list + 1] = unit end
    end
    return list
end

-- A dwarf only takes up or puts down a tool when the game goes through its
-- equipment, and the game does not do that for a labor written straight onto
-- the dwarf: without this a new miner never fetched a pick, and so never dug
-- (up to 1.0.3).
local function recheck_equipment(unit)
    unit.uniform.pickup_flags.update = true
end

-- the dwarf's best rating among the labor's skills
local function rating(unit, labor)
    local best = -1
    for _, skill in ipairs(SKILLS[labor]) do
        best = math.max(best, dfhack.units.getNominalSkill(unit, skill))
    end
    return best
end

-- unit ids holding a hospital post
local function medical_posts()
    local posts = {}
    local medical = {DOCTOR=true, DIAGNOSTICIAN=true, SURGEON=true, BONE_DOCTOR=true}
    for _, occupation in ipairs(df.global.world.occupations.all) do
        if medical[df.occupation_type[occupation.type] or ''] and occupation.unit_id ~= -1 then
            posts[occupation.unit_id] = true
        end
    end
    return posts
end

local function chief_medical(unit)
    for _, post in ipairs(dfhack.units.getNoblePositions(unit) or {}) do
        if post.position.code:find('MEDICAL') then return true end
    end
    return false
end

-- what each labor should be for one dwarf: labor -> true / false (a labor
-- left out is not to be touched)
local function wanted(unit, posts)
    local want = {}
    for labor in pairs(CORE) do want[labor] = true end
    local keep_medical = posts[unit.id] or chief_medical(unit)
    for labor in pairs(SKILLS) do
        if not IS_TOOL[labor] and not (MEDICAL[labor] and keep_medical) then
            want[labor] = rating(unit, labor) >= NOVICE
        end
    end
    -- one tool labor at most: the best skilled; on a tie, the one already on
    local best, best_rating
    for _, labor in ipairs(TOOL_LABORS) do
        local r = rating(unit, labor)
        if r >= NOVICE and (not best or r > best_rating
            or (r == best_rating and unit.status.labors[labor] and not unit.status.labors[best]))
        then
            best, best_rating = labor, r
        end
    end
    for _, labor in ipairs(TOOL_LABORS) do want[labor] = labor == best end
    return want
end

-- The old labor menu (0.47): its groups and their labors, in its order and its
-- words. Architecture and alchemy are no longer in the game, nor is
-- construction removal as a labor of its own; what was stone detailing is now
-- the three after masonry.
local GROUPS = {
    {name='Mining', {LABOR.MINE, 'Mining'}},
    {name='Woodworking',
        {LABOR.CARPENTER, 'Carpentry'}, {LABOR.BOWYER, 'Crossbow-making'}, {LABOR.CUTWOOD, 'Wood Cutting'}},
    {name='Stoneworking',
        {LABOR.MASON, 'Masonry'}, {LABOR.STONE_CARVER, 'Stone Carving'}, {LABOR.STONECUTTER, 'Stonecutting'},
        {LABOR.ENGRAVER, 'Stone Engraving'}},
    {name='Hunting/Related',
        {LABOR.ANIMALTRAIN, 'Animal Training'}, {LABOR.ANIMALCARE, 'Animal Care'}, {LABOR.HUNT, 'Hunting'},
        {LABOR.TRAPPER, 'Trapping'}, {LABOR.DISSECT_VERMIN, 'Small Animal Dissection'}},
    {name='Healthcare',
        {LABOR.DIAGNOSE, 'Diagnosis'}, {LABOR.SURGERY, 'Surgery'}, {LABOR.BONE_SETTING, 'Setting Bones'},
        {LABOR.SUTURING, 'Suturing'}, {LABOR.DRESSING_WOUNDS, 'Dressing Wounds'},
        {LABOR.FEED_WATER_CIVILIANS, 'Feed Patients/Prisoners'}, {LABOR.RECOVER_WOUNDED, 'Recovering Wounded'}},
    {name='Farming/Related',
        {LABOR.BUTCHER, 'Butchery'}, {LABOR.TANNER, 'Tanning'}, {LABOR.PLANT, 'Farming (Fields)'},
        {LABOR.DYER, 'Dyeing'}, {LABOR.SOAP_MAKER, 'Soap Making'}, {LABOR.BURN_WOOD, 'Wood Burning'},
        {LABOR.POTASH_MAKING, 'Potash Making'}, {LABOR.LYE_MAKING, 'Lye Making'}, {LABOR.MILLER, 'Milling'},
        {LABOR.BREWER, 'Brewing'}, {LABOR.HERBALIST, 'Plant Gathering'}, {LABOR.PROCESS_PLANT, 'Plant Processing'},
        {LABOR.MAKE_CHEESE, 'Cheese Making'}, {LABOR.MILK, 'Milking'}, {LABOR.GELD, 'Gelding'},
        {LABOR.SHEARER, 'Shearing'}, {LABOR.SPINNER, 'Spinning'}, {LABOR.COOK, 'Cooking'},
        {LABOR.PRESSING, 'Pressing'}, {LABOR.BEEKEEPING, 'Beekeeping'}},
    {name='Fishing/Related',
        {LABOR.FISH, 'Fishing'}, {LABOR.CLEAN_FISH, 'Fish Cleaning'}, {LABOR.DISSECT_FISH, 'Fish Dissection'}},
    {name='Metalsmithing',
        {LABOR.SMELT, 'Furnace Operating'}, {LABOR.FORGE_WEAPON, 'Weaponsmithing'}, {LABOR.FORGE_ARMOR, 'Armoring'},
        {LABOR.FORGE_FURNITURE, 'Blacksmithing'}, {LABOR.METAL_CRAFT, 'Metalcrafting'}},
    {name='Jewelry', {LABOR.CUT_GEM, 'Gem Cutting'}, {LABOR.ENCRUST_GEM, 'Gem Setting'}},
    {name='Crafts',
        {LABOR.LEATHER, 'Leatherworking'}, {LABOR.WOOD_CRAFT, 'Woodcrafting'}, {LABOR.STONE_CRAFT, 'Stonecrafting'},
        {LABOR.BONE_CARVE, 'Bone Carving'}, {LABOR.GLASSMAKER, 'Glassmaking'}, {LABOR.WEAVER, 'Weaving'},
        {LABOR.CLOTHESMAKER, 'Clothesmaking'}, {LABOR.EXTRACT_STRAND, 'Strand Extraction'},
        {LABOR.POTTERY, 'Pottery'}, {LABOR.GLAZING, 'Glazing'}, {LABOR.WAX_WORKING, 'Wax Working'},
        {LABOR.PAPERMAKING, 'Papermaking'}, {LABOR.BOOKBINDING, 'Bookbinding'}},
    {name='Engineering',
        {LABOR.SIEGECRAFT, 'Siege Engineering'}, {LABOR.SIEGEOPERATE, 'Siege Operating'},
        {LABOR.MECHANIC, 'Mechanics'}, {LABOR.OPERATE_PUMP, 'Pump Operating'}},
    {name='Hauling',
        {LABOR.HAUL_STONE, 'Stone Hauling'}, {LABOR.HAUL_WOOD, 'Wood Hauling'}, {LABOR.HAUL_ITEM, 'Item Hauling'},
        {LABOR.HAUL_BODY, 'Burial'}, {LABOR.HAUL_FOOD, 'Food Hauling'}, {LABOR.HAUL_REFUSE, 'Refuse Hauling'},
        {LABOR.HAUL_FURNITURE, 'Furniture Hauling'}, {LABOR.HAUL_ANIMALS, 'Animal Hauling'},
        {LABOR.HAUL_TRADE, 'Trade Good Hauling'}, {LABOR.HAUL_WATER, 'Water Hauling'},
        {LABOR.HANDLE_VEHICLES, 'Push/Haul Vehicles'}},
    {name='Other Jobs',
        {LABOR.CLEAN, 'Cleaning'}, {LABOR.PULL_LEVER, 'Lever Operation'}, {LABOR.BUILD_ROAD, 'Road Building'},
        {LABOR.BUILD_CONSTRUCTION, 'Wall/Floor Construction'}},
}

local NAMES = {[76]='Construction Removal'}
local LONGEST_GROUP = 0
do
    for _, group in ipairs(GROUPS) do
        for i = #group, 1, -1 do
            local labor, name = group[i][1], group[i][2]
            -- (should a later DFHack call one of them something else)
            if labor then NAMES[labor] = name else table.remove(group, i) end
        end
    end
    -- a labor that a later version of the game adds goes at the end of its group
    for labor in ipairs(LABOR) do
        local attrs = LABOR.attrs[labor]
        if attrs.caption and not NAMES[labor] then
            NAMES[labor] = attrs.caption
            for _, group in ipairs(GROUPS) do
                if df.unit_labor_category[attrs.category] == group.name:match('^%a+') then
                    table.insert(group, {labor, attrs.caption})
                end
            end
        end
    end
    for _, group in ipairs(GROUPS) do LONGEST_GROUP = math.max(LONGEST_GROUP, #group) end
end

local function labor_name(labor)
    return NAMES[labor] or tostring(LABOR[labor] or labor)
end

-- Switch one labor of one dwarf. Mining, wood cutting and hunting exclude one
-- another, as they always have: switching one on switches the others off.
function set_labor(unit, labor, on)
    if IS_TOOL[labor] then
        if on then
            for _, other in ipairs(TOOL_LABORS) do unit.status.labors[other] = false end
        end
        recheck_equipment(unit)
    end
    unit.status.labors[labor] = on
end

-- Give one dwarf the defaults (or, with dry, only count what would change).
local function apply_to(unit, posts, dry, changes)
    local changed = 0
    for labor, on in pairs(wanted(unit, posts)) do
        if unit.status.labors[labor] ~= on then
            changed = changed + 1
            if changes then
                local entry = changes[labor] or {on=0, off=0}
                entry[on and 'on' or 'off'] = entry[on and 'on' or 'off'] + 1
                changes[labor] = entry
            end
            if not dry then
                unit.status.labors[labor] = on
                if IS_TOOL[labor] then recheck_equipment(unit) end
            end
        end
    end
    return changed
end

-- skilled labors that nobody would have
local function unmanned(units, posts)
    local held = {}
    for _, unit in ipairs(units) do
        local want = wanted(unit, posts)
        for labor in pairs(SKILLS) do
            local on = want[labor]
            if on == nil then on = unit.status.labors[labor] end
            if on then held[labor] = true end
        end
    end
    local names = {}
    for labor in pairs(SKILLS) do
        if not held[labor] then names[#names + 1] = labor_name(labor) end
    end
    table.sort(names)
    return names
end

-- DFHack's own labor automation (autolabor / labormanager, the M key on the
-- work details page) sets labors itself: while it runs, this stands aside.
function automation_running()
    local ok, plugin = pcall(require, 'plugins.autolabor')
    return ok and plugin and plugin.isEnabled and plugin.isEnabled() or false
end

function is_on()
    if not dfhack.isMapLoaded() or not dfhack.world.isFortressMode() then return false end
    return state().on == true
end

local function hold_work_details_off()
    df.global.game.external_flag.automatic_professions_disabled = true
end

-- Returns: dwarves changed, settings changed, the names of the skilled labors
-- nobody has afterwards, and (for the report) per-labor counts of changes.
function apply_all(dry)
    local data = state()
    local units = adults()
    local posts = medical_posts()
    local empty = unmanned(units, posts)
    local dwarves, total, changes = 0, 0, {}
    for _, unit in ipairs(units) do
        local n = apply_to(unit, posts, dry, changes)
        if n > 0 then dwarves = dwarves + 1 end
        total = total + n
        if not dry then data.seen[tostring(unit.id)] = true end
    end
    if not dry then save(data) end
    return dwarves, total, empty, changes
end

-- With `keep` everyone's labors stay as they are; otherwise every adult gets
-- the defaults, and what apply_all() returns is returned.
function switch_on(keep)
    local data = state()
    data.on = true
    if keep then
        -- nobody counts as a newcomer, those away on a mission included
        for _, unit in ipairs(df.global.world.units.all) do
            if is_worker(unit) then data.seen[tostring(unit.id)] = true end
        end
    end
    save(data)
    hold_work_details_off()
    if not keep then return apply_all() end
end

function switch_off()
    local data = state()
    data.on = false
    save(data)
    df.global.game.external_flag.automatic_professions_disabled = false
    -- Left to itself the game would only hand labors out again when a work
    -- detail is next changed.
    for _, unit in ipairs(adults()) do dfhack.units.setAutomaticProfessions(unit) end
end

-- Called now and then by the classic-controls overlay while a fort is up:
-- keeps the game from handing labors out again (the game forgets that switch
-- when a fort is loaded) and gives newcomers their defaults.
function tick()
    if not is_on() or automation_running() then return end
    hold_work_details_off()
    local data = state()
    local posts
    local newcomers = 0
    for _, unit in ipairs(adults()) do
        local id = tostring(unit.id)
        if not data.seen[id] then
            posts = posts or medical_posts()
            apply_to(unit, posts)
            data.seen[id] = true
            newcomers = newcomers + 1
        end
    end
    if newcomers > 0 then save(data) end
    return newcomers
end

---------------------------------------------------------------------------
-- the old labor menu (v, p, l)
---------------------------------------------------------------------------
--
-- A page, not a window: the classic-controls overlay draws it over the list of
-- work details on a dwarf's Labor page, which has no say while labors are set
-- per dwarf, and gives it the keys first. It works as in 0.47: Enter opens a
-- group or switches a labor, Shift+Enter switches a whole group, Esc goes back.
-- The colors are the old ones too: a group is white with all of its labors on,
-- grey with some and dark with none. But the game's two greys are now almost
-- the same, so each row also says it in words; and the name of the selected
-- row, which used to keep its color on the green, is black there, since the
-- green has become too bright for the others. New is the dwarf's skill at
-- each labor.

local NAME_W, STATE_W = 26, 10

LaborMenu = defclass(LaborMenu, widgets.Panel)
LaborMenu.ATTRS{
    frame_background=gui.CLEAR_PEN,
    list_step=DEFAULT_NIL,      -- the overlay's reading of the - and = keys
}

function LaborMenu:init()
    local function key(text) return {text=text, pen=COLOR_LIGHTGREEN} end
    local function either(group_text, labor_text)
        return function()
            local _, row = self.subviews.list:getSelected()
            return row and row.group and group_text or labor_text
        end
    end
    self:addviews{
        widgets.List{
            view_id='list',
            frame={t=1, l=2, r=1, h=LONGEST_GROUP},
            on_submit=self:callback('press'),
            on_submit2=function(_, row) self:switch(row.labors) end,
        },
        widgets.Label{
            view_id='keys',
            frame={l=2, h=2},
            text={
                key('- ='), ': select  ', key('Enter'), {text=either(': open  ', ': switch')},
                {text=either('Shift+Enter', ''), pen=COLOR_LIGHTGREEN}, {text=either(': switch all of it', '')}, NEWLINE,
                key('v'), ': next dwarf  ', key('Esc'),
                {text=function() return self.group and ': back' or ': done' end},
            },
        },
    }
end

-- the keys stand under the longest list there is, or at the lower edge of a
-- small screen (where that list scrolls)
function LaborMenu:postComputeFrame(body)
    local rows = math.min(LONGEST_GROUP, body.height - 4)
    self.subviews.list.frame.h = rows
    self.subviews.keys.frame.t = rows + 2
end

-- The overlay calls this before each frame and each key with the creature
-- whose Labor page is on show, or nil. Returns whether there is a menu for it.
function LaborMenu:show_unit(unit)
    local up = can_work(unit) and not automation_running()
    -- (the overlay only looks now and then whether this fort has classic
    -- labors on: another one may have been loaded since)
    if up and self.unit_id ~= unit.id then up = is_on() end
    if not up then
        self.unit, self.unit_id, self.group = nil, nil, nil
        return false
    end
    self.unit = unit
    if self.unit_id ~= unit.id then
        self.unit_id = unit.id
        tick()      -- a newcomer gets the defaults before you change them
        -- the next dwarf: a group that is open stays open, the list of groups
        -- starts from its top again, as it did
        self:fill(self.group and self.subviews.list:getSelected() or 1)
    end
    return true
end

-- the dwarf's skill at a labor, in words; nothing for one it has not learnt
local function skill_text(unit, labor)
    local level = SKILLS[labor] and rating(unit, labor) or 0
    return level >= NOVICE and df.skill_rating.attrs[math.min(level, 20)].caption or ''
end

-- how many of a row's labors are on, in words and as a color
function LaborMenu:row_state(labors)
    local on = 0
    for _, labor in ipairs(labors) do
        if self.unit.status.labors[labor] then on = on + 1 end
    end
    if on == #labors then return 'on', COLOR_WHITE end
    if on == 0 then return '-', COLOR_DARKGREY end
    return ('%d of %d'):format(on, #labors), COLOR_GREY
end

-- the rows: the open group's labors, or all the groups (mining is a labor
-- among them)
function LaborMenu:fill(selected)
    local rows = {}
    for i, entry in ipairs(self.group or GROUPS) do
        local row = {labors={}}
        if self.group then
            row.labors[1] = entry[1]
        else
            for j, labor in ipairs(entry) do row.labors[j] = labor[1] end
            if #entry > 1 then row.group = entry end
        end
        local function color()
            local _, pen = self:row_state(row.labors)
            return pen
        end
        row.text = {
            {text=self.group and entry[2] or entry.name, width=NAME_W, pen=function()
                local selected = self.subviews.list:getSelected() == i
                return selected and {fg=COLOR_BLACK, bg=COLOR_GREEN} or color()
            end},
            {text=function() return (self:row_state(row.labors)) end, width=STATE_W, pen=color},
            {text=row.group and '' or skill_text(self.unit, row.labors[1]), pen=COLOR_CYAN},
        }
        rows[i] = row
    end
    self.subviews.list:setChoices(rows, selected)
end

-- all on, or all off if they already were
function LaborMenu:switch(labors)
    local on = false
    for _, labor in ipairs(labors) do on = on or not self.unit.status.labors[labor] end
    for _, labor in ipairs(labors) do set_labor(self.unit, labor, on) end
end

function LaborMenu:press(_, row)
    if row.group then
        self.group = row.group
        self:fill(1)
    else
        self:switch(row.labors)
    end
end

function LaborMenu:back()
    local index = 1
    for i, group in ipairs(GROUPS) do
        if group == self.group then index = i end
    end
    self.group = nil
    self:fill(index)
end

function LaborMenu:onInput(keys)
    local list = self.subviews.list
    -- the mouse: what is on the menu must not reach the game's list under it
    if keys._MOUSE_L or keys._MOUSE_R or keys._MOUSE_M or keys.CONTEXT_SCROLL_UP or keys.CONTEXT_SCROLL_DOWN then
        if not self:getMouseFramePos() then return false end
        if keys._MOUSE_R then
            if not self.group then return false end
            self:back()
        else
            self:inputToSubviews(keys)
        end
        return true
    end
    local step = self.list_step(keys)
    if step then
        list:setSelected((list:getSelected() - 1 + step) % #list:getChoices() + 1)
    elseif keys.SEC_SELECT or keys.SELECT_ALL then      -- (Shift+Enter also sends SELECT)
        list:submit2()
    elseif keys.SELECT then
        list:submit()
    elseif keys.LEAVESCREEN and self.group then
        self:back()
    else
        return false
    end
    return true
end

if dfhack_flags.module then return end

if not dfhack.isMapLoaded() or not dfhack.world.isFortressMode() then
    qerror('classic-labors needs a fort to be loaded')
end

local function report(dwarves, total, empty, changes, dry)
    print(('%d labor settings %s on %d dwarves.'):format(total, dry and 'would change' or 'changed', dwarves))
    local lines = {}
    for labor, entry in pairs(changes) do
        local parts = {}
        if entry.on > 0 then parts[#parts + 1] = ('on for %d'):format(entry.on) end
        if entry.off > 0 then parts[#parts + 1] = ('off for %d'):format(entry.off) end
        lines[#lines + 1] = ('  %s: %s'):format(labor_name(labor), table.concat(parts, ', '))
    end
    table.sort(lines)
    for _, line in ipairs(lines) do print(line) end
    if #empty > 0 then
        print(('%d skilled labors %s nobody (no one is a novice at them):'):format(#empty, dry and 'would have' or 'have'))
        print('  ' .. table.concat(empty, ', '))
    end
end

local command = ({...})[1]
if (command == 'on' or command == 'keep' or command == 'apply') and automation_running() then
    qerror("DFHack's labor automation is running: switch it off first (M on the work details page, or 'autolabor disable')")
end
if command == 'on' then
    local dwarves, total, empty, changes = switch_on()
    print('Classic labors are on for this fort. Work details are set aside.')
    report(dwarves, total, empty, changes)
elseif command == 'keep' then
    switch_on(true)
    print('Classic labors are on for this fort. Work details are set aside, and')
    print("everyone's labors are as they were.")
elseif command == 'off' then
    switch_off()
    print('Classic labors are off. Everyone has the labors the work details give them again.')
elseif command == 'apply' then
    if not is_on() then qerror('classic labors are off for this fort: use "classic-labors on"') end
    report(apply_all())
elseif command == 'preview' then
    local dwarves, total, empty, changes = apply_all(true)
    report(dwarves, total, empty, changes, true)
elseif not command then
    print('Classic labors are ' .. (is_on() and 'ON' or 'off') .. ' for this fort.')
    if automation_running() then print("DFHack's labor automation is running and is the one setting labors.") end
    print("The game's work details are " ..
        (df.global.game.external_flag.automatic_professions_disabled and 'set aside.' or 'in charge.'))
else
    qerror('usage: classic-labors [preview | on | keep | apply | off]')
end
