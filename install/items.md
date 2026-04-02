# HBS Petty Crime - Item Definitions

Add these items to your `ox_inventory/data/items.lua` file.

## Tool Items

```lua
['wire_cutters'] = {
    label = 'Wire Cutters',
    weight = 500,
    stack = false,
    close = true,
    description = 'A pair of wire cutters for stripping wire.',
},

['angle_grinder'] = {
    label = 'Angle Grinder',
    weight = 2000,
    stack = false,
    close = true,
    description = 'A portable angle grinder. Loud but effective.',
},

['screwdriver'] = {
    label = 'Screwdriver',
    weight = 300,
    stack = false,
    close = true,
    description = 'A flathead screwdriver.',
},
```

> **Note:** `lockpick` is typically already defined in most QBX/ox_inventory setups. If not, add:
```lua
['lockpick'] = {
    label = 'Lockpick',
    weight = 200,
    stack = true,
    close = true,
    description = 'A basic lockpick set.',
},
```

## Loot Items (Sellable)

```lua
['stolen_mail'] = {
    label = 'Stolen Mail',
    weight = 100,
    stack = true,
    close = true,
    description = 'An opened letter taken from a mailbox.',
},

['stolen_check'] = {
    label = 'Stolen Check',
    weight = 50,
    stack = true,
    close = true,
    description = 'A personal check taken from someone\'s mail.',
},

['stolen_jewelry'] = {
    label = 'Stolen Jewelry',
    weight = 150,
    stack = true,
    close = true,
    description = 'A small piece of jewelry found in a package.',
},

['stolen_package'] = {
    label = 'Stolen Package',
    weight = 1000,
    stack = true,
    close = true,
    description = 'A package swiped from a doorstep.',
},

['copper_wire'] = {
    label = 'Copper Wire',
    weight = 500,
    stack = true,
    close = true,
    description = 'Stripped copper wire. Worth something to the right buyer.',
},

['catalytic_converter'] = {
    label = 'Catalytic Converter',
    weight = 5000,
    stack = true,
    close = true,
    description = 'A catalytic converter cut from a vehicle.',
},

['stolen_snacks'] = {
    label = 'Stolen Snacks',
    weight = 100,
    stack = true,
    close = true,
    description = 'Snacks pocketed from a store shelf.',
},

['stolen_smokes'] = {
    label = 'Stolen Cigarettes',
    weight = 50,
    stack = true,
    close = true,
    description = 'A pack of cigarettes lifted from a store.',
},

['stolen_drinks'] = {
    label = 'Stolen Drinks',
    weight = 150,
    stack = true,
    close = true,
    description = 'Drinks swiped from a store cooler.',
},

['stolen_newspapers'] = {
    label = 'Stolen Newspapers',
    weight = 200,
    stack = true,
    close = true,
    description = 'A stack of newspapers taken from a stand.',
},

['stolen_wallet'] = {
    label = 'Stolen Wallet',
    weight = 50,
    stack = true,
    close = true,
    description = 'A wallet lifted from an unsuspecting pedestrian.',
},

['stolen_phone'] = {
    label = 'Stolen Phone',
    weight = 100,
    stack = true,
    close = true,
    description = 'A phone pickpocketed from someone.',
},
```

## Quick Copy (All Items)

```lua
-- HBS Petty Crime Items
['wire_cutters'] = { label = 'Wire Cutters', weight = 500, stack = false, close = true },
['angle_grinder'] = { label = 'Angle Grinder', weight = 2000, stack = false, close = true },
['screwdriver'] = { label = 'Screwdriver', weight = 300, stack = false, close = true },
['stolen_mail'] = { label = 'Stolen Mail', weight = 100, stack = true, close = true },
['stolen_check'] = { label = 'Stolen Check', weight = 50, stack = true, close = true },
['stolen_jewelry'] = { label = 'Stolen Jewelry', weight = 150, stack = true, close = true },
['stolen_package'] = { label = 'Stolen Package', weight = 1000, stack = true, close = true },
['copper_wire'] = { label = 'Copper Wire', weight = 500, stack = true, close = true },
['catalytic_converter'] = { label = 'Catalytic Converter', weight = 5000, stack = true, close = true },
['stolen_snacks'] = { label = 'Stolen Snacks', weight = 100, stack = true, close = true },
['stolen_smokes'] = { label = 'Stolen Cigarettes', weight = 50, stack = true, close = true },
['stolen_drinks'] = { label = 'Stolen Drinks', weight = 150, stack = true, close = true },
['stolen_newspapers'] = { label = 'Stolen Newspapers', weight = 200, stack = true, close = true },
['stolen_wallet'] = { label = 'Stolen Wallet', weight = 50, stack = true, close = true },
['stolen_phone'] = { label = 'Stolen Phone', weight = 100, stack = true, close = true },
```
