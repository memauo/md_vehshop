ESX = exports["es_extended"]:getSharedObject()

RegisterNetEvent("md_carshop:payment", function(model, price, payment, curClr, tp)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then 
        return 
    end
    price = tonumber(price)
    if payment == 1 then
        if exports.ox_inventory then
            local count = exports.ox_inventory:Search(src, 'count', 'money')

            if count < price then
                TriggerClientEvent('ox_lib:notify', src, {type="error", description="You dont have enough money"})
                return
            end
            if count > price or count==price then
                local plate = GeneratePlate()
                local props = {
                    model = GetHashKey(model),
                    plate = plate,
                    color1 = curClr or 0,
                    color2 = 111
                }
                MySQL.insert('INSERT INTO owned_vehicles (owner, plate, vehicle, type, stored) VALUES (?, ?, ?, ?, ?)', {
                    xPlayer.identifier,
                    plate,
                    json.encode(props),
                    tp,
                    1
                })

                TriggerClientEvent('ox_lib:notify', src, {type="success", description="You bought: "..model.." - ".. plate.. " Vehicle has been placed into a garage"})
                exports.ox_inventory:RemoveItem(src, 'money', price)
            end

        end
    end
    if payment == 2 then
        local bankBalance = xPlayer.getAccount('bank').money
        if bankBalance >= price then
            xPlayer.removeAccountMoney('bank', price)
            local plate = GeneratePlate()
                local props = {
                    model = GetHashKey(model),
                    plate = plate,
                    color1 = curClr or 0,
                    color2 = 111
                }
                MySQL.insert('INSERT INTO owned_vehicles (owner, plate, vehicle, type, stored) VALUES (?, ?, ?, ?, ?)', {
                    xPlayer.identifier,
                    plate,
                    json.encode(props),
                    tp,
                    1
                })

                TriggerClientEvent('ox_lib:notify', src, {type="success", description="You bought: "..model.." - ".. plate.. " Vehicle has been placed into a garage"})
        else
            TriggerClientEvent('ox_lib:notify', src, {type="error", description="You dont have enough money"})
            return
        end
    end

end)

function GeneratePlate()
    local plate = ("M%03d%s"):format(math.random(1,999), string.char(math.random(65,90), math.random(65,90)))
    return plate
end
