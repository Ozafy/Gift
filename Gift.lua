local AddonName, AddonNS = ...

local giftFrame = CreateFrame("Frame",nil,UIParent);
local giftItems = false
local giftItemsAllTrades = false
local currentItemIndex = 1
local debug = false

local ITEM_IDS = {
    7228, -- icecream
    17197  -- cookie
    --5530, --blinding powder
    --5140 -- flash powder
}

local function printDebug(...)
    if debug then
        print(...)
    end
end

local function FindOneItem(itemID)
    local countFound = 0
    local bagFound, slotFound
    local emptyBag, emptyBagSlot
    for bag = 0, 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID == itemID and (countFound == 0 or countFound > info.stackCount) then
                bagFound, slotFound, countFound = bag, slot, info.stackCount
            else if not info and not emptyBag then
                    emptyBag = bag
                    emptyBagSlot = slot
                end
            end
        end
    end
    if not emptyBag then
        print("No empty bag space found for item " .. itemID)
        return
    end
    if countFound>1 then
        ClearCursor()
        C_Container.SplitContainerItem(bagFound, slotFound, 1)
        C_Container.PickupContainerItem(emptyBag, emptyBagSlot)
        return bagFound, slotFound, true
    elseif (countFound==1) then
        return bagFound, slotFound, false
    else
        print("Did not find item " .. itemID)
    end
end

local function PlaceItems()
    local itemID = ITEM_IDS[currentItemIndex]
    local bag, slot, wait = FindOneItem(itemID)
    if wait then
        printDebug("Waiting for split to complete...")
        C_Timer.After(2, function()
            PlaceItems()
        end)
        return
    end
    if bag and slot then
        printDebug("Trading item " .. itemID)
        C_Container.PickupContainerItem(bag, slot)
        ClickTradeButton(currentItemIndex)
    end
    currentItemIndex = currentItemIndex + 1
    if currentItemIndex <= #ITEM_IDS then
        PlaceItems()
    end
end


local function Reset()
    ClearCursor()
    giftItems = false
    currentItemIndex = 1
end

giftFrame:SetScript("OnEvent", function(self, event)
    if event == "TRADE_SHOW" and (giftItems or giftItemsAllTrades) then
        PlaceItems()
    end
    if event == "TRADE_CLOSED" and (giftItems or giftItemsAllTrades) then
        Reset()
    end
end)

giftFrame:RegisterEvent("TRADE_SHOW")
giftFrame:RegisterEvent("TRADE_CLOSED")

SLASH_GIFT1 = "/gift"
SlashCmdList.GIFT = function(msg, ...)
    if msg == "t" then
        if UnitExists("target") and UnitIsPlayer("target") and not UnitIsUnit("target", "player") then
            giftItems = true
            InitiateTrade("target")
        else
            print("Target another player first")
        end
    elseif msg == "g" then
            giftItemsAllTrades = not giftItemsAllTrades
            print("Gift to all trades: " .. (giftItemsAllTrades and "ON" or "OFF"))
    elseif msg == "r" then
        Reset()
        print("Reset complete")
    else
        print("Usage: /gift t to trade a person, /gift g to gift to everyone, /gift r to reset if buggy")
    end
end
