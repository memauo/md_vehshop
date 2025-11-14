local curShop = 0
local curSName = ''
local curClr = 0
local curType = ''
local cam = nil
ESX = nil
local playerJob = nil

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(10)
    end
end)

function GetPlayerJob()
    if ESX and ESX.PlayerData and ESX.PlayerData.job then
        playerJob = ESX.PlayerData.job
    end
    return playerJob
end
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    ESX.PlayerData = xPlayer
    playerJob = xPlayer.job
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    playerJob = job
    ESX.PlayerData.job = job
end)
Citizen.CreateThread(function()
    
        for i=1, #Config.Shops do
            local shop = Config.Shops[i]
            if shop.blip==true then
                blip = AddBlipForCoord(shop.pos.x ,shop.pos.y,0)
                SetBlipSprite(blip, shop.sprite)
                SetBlipColour(blip, shop.color)
                SetBlipScale(blip, shop.size )
                BeginTextCommandSetBlipName("STRING")
                AddTextComponentString(shop.name)
                EndTextCommandSetBlipName(blip)
            end
        end
        while true do
            playerJob = ESX.PlayerData.job
        if playerJob then
            for i=1, #Config.Shops do
                local shop = Config.Shops[i]
                for _, jobName in ipairs(shop.jobs) do
                    if jobName == playerJob.name or shop.jobs[1] == 1 then
                        local pos = shop.pos
                        DrawMarker(
                            2, pos.x, pos.y, pos.z,
                            0.0,0.0,0.0,0.0,0.0,0.0,
                            0.3,0.3,0.3,0,255,0,150,
                            false,true,2,false,nil,nil,false
                        )

                        local dist = #(GetEntityCoords(PlayerPedId()) - pos)
                        if IsControlJustReleased(0, 38) and dist < 3 then
                            local ped = PlayerPedId()
                            curShop = i
                            curSName = shop.name
                            local ps = shop.pos
                            SetEntityCoords(ped, pos.x, pos.y, pos.z+10, false, false, false, true)
                            cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
                            local campos = shop.campos
                            local camrot = shop.camrot
                            SetCamCoord(cam, campos.x, campos.y, campos.z)
                            PointCamAtCoord(cam, camrot.x, camrot.y, camrot.z)
                            SetCamActive(cam, true)
                            RenderScriptCams(true, false, 0, true, true)
                            SetNuiFocus(true, true)
                            SendNUIMessage({action="openShop", categories=shop.categories, vehicles=shop.vehicles, typs=shop.vehicles.type})
                            print(shop.vehicles.type)
                        end
                    end
                end
            end
        end
        Citizen.Wait(5)
    end
    
end)

local vehicle = nil
RegisterNUICallback("closeMenu",function(cb)
    local ped = PlayerPedId()
    local pos = Config.Shops[curShop].pos
    SetEntityCoords(ped, pos.x, pos.y, pos.z, false, false, false, true)
    RenderScriptCams(false, false, 0, true, true)
    DestroyCam(cam, false)
    SetNuiFocus(false, false)
    DeleteVehicle(vehicle)
end)

local isSpawning = false
local vehicle = nil

RegisterNUICallback("spawnveh", function(data, cb)
    if isSpawning then 
        print("^1Spawn already in progress!^0") 
        return 
    end

    isSpawning = true

    local model = data.veh
    local hash = joaat(model)

    if DoesEntityExist(vehicle) then
        DeleteVehicle(vehicle)
        vehicle = nil
    end

    RequestModel(hash)
    local timeout = 0
    while not HasModelLoaded(hash) do 
        Wait(10) 
        timeout = timeout + 1
        if timeout > 300 then 
            print("^1Model load timeout^0")
            isSpawning = false
            return 
        end
    end

    local spawnpos = Config.Shops[curShop].spawnpos
    vehicle = CreateVehicle(hash, spawnpos.x, spawnpos.y, spawnpos.z, spawnpos.w, false, false)
    if not DoesEntityExist(vehicle) then
        print("^1Vehicle not spawned^0")
        isSpawning = false
        return
    end

    SetPedIntoVehicle(PlayerPedId(), vehicle, -1)
    SetModelAsNoLongerNeeded(hash)

    SetVehicleModKit(vehicle, 0)
    for i = 0, 49 do
        SetVehicleMod(vehicle, i, -1, false)
    end
    SetVehicleColours(vehicle, 111, 111)
    SetVehicleExtraColours(vehicle, 111, 111) 
    for extra = 0, 20 do
        if DoesExtraExist(vehicle, extra) then
            SetVehicleExtra(vehicle, extra, 1)
        end
    end

    WashDecalsFromVehicle(vehicle, 1.0)
    SetVehicleDirtLevel(vehicle, 0.0)
    SetVehicleEngineHealth(vehicle, 1000.0)
    SetVehicleBodyHealth(vehicle, 1000.0)
    SetVehicleFixed(vehicle)
    SetVehicleRadioEnabled(vehicle, false)

    local seats = GetVehicleModelNumberOfSeats(GetEntityModel(vehicle))
    local maxSpeed = math.floor(GetVehicleModelMaxSpeed(GetEntityModel(vehicle)) * 3.6 + 0.5)
    local accel = GetVehicleModelAcceleration(GetEntityModel(vehicle))
    local brake = GetVehicleModelMaxBraking(GetEntityModel(vehicle))

    SendNUIMessage({
        action = "setveh",
        seats = seats,
        maxSpeed = maxSpeed,
        accel = accel,
        brake = brake,
        curShop = curShop,
        curSName = curSName,
    })

    isSpawning = false
end)


RegisterNUICallback("setcolor",function(data, cb)
    local veh = GetVehiclePedIsIn(PlayerPedId(), false)
    local _, secColor = GetVehicleColours(veh)
    SetVehicleColours(veh, data.curcolor, 111)
    curClr=data.curcolor
end)

RegisterNUICallback("buy",function(data, cb)
    local ped = PlayerPedId()
    local model = data.v
    local hash = GetHashKey(model) 
    local payment = data.n
    local cost = data.c
    local tp = data.typ
    TriggerServerEvent("md_carshop:payment", model, cost, payment, curClr, tp)
end)
