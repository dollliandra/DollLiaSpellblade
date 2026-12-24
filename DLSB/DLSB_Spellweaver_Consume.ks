 //////////////////////////////////////////////////////
// DLSB - Doll.Lia's Spellblade Class               //
// Use DLSB_ as the prefix for any new content.     //
//////////////////////////////////////////////////////
 // File contains raw data for Spellweaver functionality that was clogging the main file.
 
//#region Spellfletching
// Convert a Spellweaver into an enchanted arrow.
const DLSB_ARCANEARCHERY_PENALTY              = 0.66
KDAddEvent(KDEventMapSpell, "playerCast", "DLSB_Spellweaver_Spellfletching", (e, spell, data) => {

    // Cloned from ArrowFireSpell
    if (data.bulletfired && data.bulletfired.bullet?.spell?.tags?.some((t) => { return e.tags.includes(t); }) && KDGameData.AncientEnergyLevel > (e.energyCost || 0)
        && KDGameData.DollLia.Spellblade.spellweaver[0])        // Check for a Spellweaver buff
    {
        // TODO - Read the properties of the buff to generate a spell
        let fletchingSource = Object.assign({}, KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]])
        // Consume the buff.
        KinkyDungeonExpireBuff(KinkyDungeonPlayerEntity, KDGameData.DollLia.Spellblade.spellweaver[0])
        KDGameData.DollLia.Spellblade.spellweaver.shift();

        //console.log(data)
        //console.log(fletchingSource)

        // Copy the arrow crit?
        //let arrowCrit = data.bulletfired.bullet.damage.crit


        let fletchedSpell = {
            // Needs configuring per spell
            landsfx: "ArrowBolt",                                               // Might do a custom sound later.
            //name: "DLSB_Arrow_GENERIC",                                         // Eventually DLSP_Arrow + spellweaver's school
            name: "DLSB_Arrow_" + fletchingSource.DLSB_Spellweaver_SpellTag,    // Controls the loaded sprite
            color: fletchingSource.aura,                                        // Use color from Spellweaver buff.
            onhit:"",
            //aoe: 1, 
            
            tags: ["arrowspecial"], 
            sfx: "FireSpell", manacost: 0, noMiscast: true,
            components: [], level: 1, type:"bolt", projectileTargeting:true,
            faction: "Player",
            events: [
                {trigger: "bulletHitEnemy", type: "Arrow"},
            ],
            noDirectDamage: true, delay: 0, range: 7.5, lifetime: 1,

            // Damage is handled by the event, so don't do damage here.
            power:      0,//fletchingSource.power,
            damage:     fletchingSource.DLSB_Spellweaver_Type,
            crit:       fletchingSource.DLSB_Spellweaver_Crit,


            // Think this is handled by the bullet itself. Need testing.
            speed: 2.5,                         // Might make some faster. (Rubber Bullet)


            // playerEffect: {name: "HeatBlast", time: 1, damage: "fire", power: 4},
            // effectTileDurationMod: 12, effectTile: {
            //     name: "Ember",
            //     duration: -4,
            // },
        }

        KDChangeCharge("arrow", "spell", "cast", (-e.energyCost || 0));
        data.bulletfired.bullet.spell = fletchedSpell;                  //KinkyDungeonFindSpell(e.spell, true);
        data.bulletfired.bullet.name = fletchedSpell.name;              //e.spell;
        data.bulletfired.bullet.DLSB_SpellweaverBuff = fletchingSource  // Staple the buff to the arrow itself

        // Make a deep copy of the bullet's events. Otherwise, you edit the original spell, not good.
        // * NOTE - Put Spellweaver before the arrow event. We always want Spellweaver to hit in case of Summoner.
        let newEvents = [{trigger: "bulletHitEnemy", type: "DLSB_Spellfletching"}].concat(data.bulletfired.bullet.events)

        data.bulletfired.bullet.events = newEvents                      // Add the new event to the bullet.

        if (data.bulletfired.bullet.damage) {

            // These modify the damage of the arrow itself.

            // TODO - Change speed if rubber bullet spellweaver, maybe lightning too?

            // if (e.power != undefined)
            //     data.bulletfired.bullet.damage.damage += .7                      //e.power;
            // if (e.damage != undefined)
            //     data.bulletfired.bullet.damage.type = fletchedSpell.damage;     //e.damage;
            // if (e.bind != undefined)
            //     data.bulletfired.bullet.damage.bind = e.bind;
            // if (e.bindEff != undefined)
            //     data.bulletfired.bullet.damage.bindEff = e.bindEff;
            // if (e.bindType != undefined)
            //     data.bulletfired.bullet.damage.bindType = e.bindType;
            // if (e.addBind != undefined)
            //     data.bulletfired.bullet.damage.addBind = e.addBind;
            // data.bulletfired.bullet.damage.time = e.time;
        }
        // Unique to FireSpell
        // if (fletchedSpell.aoe != undefined) {
        //     data.bulletfired.bullet.hit = "aoe";
        // }
        // data.bulletfired.bullet.height = 3;
        // data.bulletfired.bullet.width = 3;
        // data.bulletfired.bullet.pierceEnemies = undefined;
        // data.bulletfired.bullet.piercing = undefined;
        //data.bulletfired.bullet.bulletColor = fletchingSource.aura//0xffaa44;
        // data.bulletfired.bullet.bulletLight = 5;
        // data.bulletfired.bullet.hitColor = 0xffaa44;
        // data.bulletfired.bullet.hitLight = 5;

    }
});



//#region Consume Spellweaver
/*****************************************************
 * playerAttack Spellweaver Event 
 * 
 * Consume the buff IF it triggers on playerAttack.
 * > Typically a damage rider-type effect.
 * > Some future buffs (Crit) might trigger on beforeCrit or duringCrit.
 *********************************************************/
KDEventMapSpell.playerAttack["DLSB_Spellweaver"] = (e, spell, data) => {
    // console.log("PLAYER ATTACK")
    // console.log(e)
    // console.log(spell)
    // console.log(data)

    //let arcaneArchery = KinkyDungeonFlags.get("DLSB_ArcaneArchery") && data?.bullet && data.bullet.bullet?.name.match(/Arrow/)

    if (
        // 1.) NOT a Bullet, or delivered by an acceptable bullet
        (!data.bullet || e.bullet
        || (data?.bullet && data.bullet.bullet?.name == "SagittaBolt") //|| arcaneArchery
        )
        // 2.) NOT a Bow
        //&& !(KinkyDungeonPlayerDamage.tags && KinkyDungeonPlayerDamage.tags.includes("bow"))

        // 3.) General Stuff
        && !data.miss && !data.disarm && data.targetX && data.targetY && data.enemy && KDHostile(data.enemy)
        // Require the use of a weapon, OR Brawler perk, OR it's an arcane arrow.
        && ((KinkyDungeonPlayerDamage.name && KinkyDungeonPlayerDamage.name != "Unarmed") || KinkyDungeonStatsChoice.get("Brawler") )//|| arcaneArchery)
    ){
        // Check that we are using a melee weapon
        if (KDCheckPrereq(null, e.prereq, e, data)) {
            // Do we have a buff?
            if(KDGameData.DollLia.Spellblade.spellweaver[0]){
                // Resolve the buff's effects.
                resolveSpellweaver(e, data, KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]], false)

                // Consume the buff.
                KinkyDungeonExpireBuff(KinkyDungeonPlayerEntity, KDGameData.DollLia.Spellblade.spellweaver[0])
                KDGameData.DollLia.Spellblade.spellweaver.shift();
            }
        }
    }
}

KDAddEvent(KDEventMapBullet, "bulletHitEnemy", "DLSB_Spellfletching", (e, b, data) => {
    // console.log("Bullet Hit Event!:")
    // console.log(b)
    // console.log(data)
    if (b && data.enemy && !KDHelpless(data.enemy) && data.enemy.hp > 0 && b.bullet?.damage
        && b.bullet?.DLSB_SpellweaverBuff       // Bullet is enchanted with spellweaver.
    ) {
        // Use the stored spellweaver buff to resolve effects.
        resolveSpellweaver(e,data,b.bullet.DLSB_SpellweaverBuff,true)
    }
});




//#region Resolve Spellweaver
////////////////////////////////////////////////////
const HEXBLADE_LIGHTHEAL = 1.5
function resolveSpellweaver(e, data, spellweaverBuff, arcaneArchery){
    // console.log(e)
    // console.log(data)
    // console.log(spellweaverBuff)

    let bonusDamage = 0;
    // Handle special case events before attack.
    switch(spellweaverBuff.DLSB_Spellweaver_SpellTag){
        case "ice":
            // Hexed Blade - Ice:  Freeze the target if slowed/drenched/bound.
            // TODO - Should this apply on bound? Uncertain.
            if(KinkyDungeonFlags.get("DLSB_HexedBlade") && data.enemy
                && (KinkyDungeonIsSlowed(data.enemy) || data.enemy.bind > 0 || (data.enemy.buffs && data.enemy.buffs.Drenched))
            ){
                // Damage the enemy as if using an ElementalEffect event.
                KinkyDungeonDamageEnemy(data.enemy, {
                    type: "ice",
                    damage: 0,
                    time: 6,
                    // bind: 0,
                    // distract: null,
                    // addBind: false,
                    // bindType: null,
                }, false, e.power < 0.5, undefined, undefined, KinkyDungeonPlayerEntity);
            }
            break; 
        case "earth":
            // If we have Stoneskin, extend it. Else, grant short-lived.
            if(KinkyDungeonFlags.get("DLSB_HexedBlade")){
                // Extend if active
                if(KinkyDungeonPlayerBuffs?.StoneSkin){
                    KinkyDungeonPlayerBuffs.StoneSkin.duration += 4;
                }
                // Grant if not.
                else{
                    KinkyDungeonApplyBuffToEntity(KinkyDungeonPlayerEntity,{id: "StoneSkin", aura: "#FF6A00", type: "Armor", duration: 4, power: 2.0, player: true, enemies: true, tags: ["defense", "armor"]});
                }
            }
            break;
        case "electric":
            // Fork via Conductivity
            if(KinkyDungeonFlags.get("DLSB_HexedBlade")){
                let conductionBuff = Object.assign({}, KDConduction);       // Deep copy KDConduction
                conductionBuff.duration = 4;                                // Custom duration
                KDApplyBuffToEntity(data.enemy, conductionBuff);            // Put it on the target

                // Find an enemy nearby and also apply it, creating a "chain lightning"
                // console.log("Chaining Lightning")
                // console.log(data.enemy)
                let nearbyEn = KDNearbyEnemies(data.enemy.x, data.enemy.y, 2, false, true);         // Get nearby enemies
                nearbyEn = nearbyEn.filter((nearTest) => {return nearTest.id != data.enemy.id})     // Filter out the initial target
                ///console.log(nearbyEn)
                if(nearbyEn && nearbyEn.length > 0){
                    // Select a random enemy nearby.
                    let targetEn = nearbyEn[Math.floor(KDRandom() * nearbyEn.length)]
                    KDApplyBuffToEntity(targetEn, conductionBuff);            // Put it on the target
                }
            }
            break;
        case "air":
            if(KinkyDungeonFlags.get("DLSB_HexedBlade")){
                let air_e = {power: 0.8, dist: 2.0}
                // Just call the Knockback function. Kinda weird solution, but it works!
                //KDEventMapWeapon.playerAttack["Knockback"](air_e, null, data)

                // Copied from Knockback event.
                if (air_e.dist && data.enemy && data.targetX && data.targetY && !data.miss && !data.disarm && !KDHelpless(data.enemy)) {
                    if (data.enemy.Enemy
                        && !data.enemy.Enemy.tags.noknockback
                        && !KDIsImmobile(data.enemy)
                    ){
                        let dist = air_e.dist;
                        if (data.enemy.Enemy.tags.unflinching || data.enemy.Enemy.tags.stunresist) {
                            dist -= 1;
                        }
                        if (data.enemy.Enemy.tags.unstoppable) {
                            dist -= 1;
                        }

                        let tilesMoved = 0
                        for (let i = 0; i < dist; i++) {
                            let newX = Math.round(data.enemy.x + (data.enemy.x - KinkyDungeonPlayerEntity.x)
                                / KDistEuclidean(data.enemy.y - KinkyDungeonPlayerEntity.y, data.enemy.x - KinkyDungeonPlayerEntity.x)
                            );
                            let newY = Math.round(data.enemy.y + (data.enemy.y - KinkyDungeonPlayerEntity.y)
                                / KDistEuclidean(data.enemy.y - KinkyDungeonPlayerEntity.y, data.enemy.x - KinkyDungeonPlayerEntity.x)
                                );
                            if (KinkyDungeonMovableTilesEnemy.includes(KinkyDungeonMapGet(newX, newY))
                                && KinkyDungeonNoEnemy(newX, newY, true)) {
                                KDMoveEntity(data.enemy, newX, newY, false);
                                KinkyDungeonSetEnemyFlag(data.enemy, "takeFF", 1);
                                KinkyDungeonRemoveBuffsWithTag(data.enemy, ["displaceend"]);
                                tilesMoved++;
                            }
                        }

                        // Handle Wall Splat Mechanic
                        if(tilesMoved < dist){
                            //let wallSplatAmt = dist - tilesMoved
                            //bonusDamage += wallSplatAmt * 0.5
                            bonusDamage += 1.5;
                            KinkyDungeonPlaySound(KinkyDungeonRootDirectory + "Audio/ClangDeep.ogg");   // Play SFX to indicate it better.
                        }
                    }
                }
            }
            break;
        case "water":
            if(KinkyDungeonFlags.get("DLSB_HexedBlade")){
                if(KDEntityHasBuff(data.enemy, "Drenched"))
                spellweaverBuff.addBind = true;
            }
            break;
        case "light":
            if(KinkyDungeonFlags.get("DLSB_HexedBlade")){
                const healPoolBuff = KDEntityGetBuff(KDPlayer(), "DamageWP");
                let healPool = 0;
                if(healPoolBuff && healPoolBuff.power > 0){
                    healPool = healPoolBuff.power
                }
                //let healAmt = (HEXBLADE_LIGHTHEAL <= healPool) ? HEXBLADE_LIGHTHEAL : healPool;
                let healAmt = Math.min(healPool, HEXBLADE_LIGHTHEAL)
                if(healAmt > 0){
                    KDChangeWill("lightheal", "heal", "LightHealDamageWP", healAmt, false);
                    //KinkyDungeonPlaySound(KinkyDungeonRootDirectory + "Audio/" + "Shield" + ".ogg", undefined, undefined);
                }
                // Add any unused healing to the raw damage.
                bonusDamage = Math.max(HEXBLADE_LIGHTHEAL - healAmt, 0)

                // // Stun the enemy if already blind
                // if(data.enemy.blind){
                //     // Damage the enemy as if using an ElementalEffect event.
                //     KinkyDungeonDamageEnemy(data.enemy, {
                //         type: "stun",
                //         damage: 0,
                //         time: 2,
                //         // bind: 0,
                //         // distract: null,
                //         // addBind: false,
                //         // bindType: null,
                //     }, false, e.power < 0.5, undefined, undefined, KinkyDungeonPlayerEntity);
                // }
                // KDBlindEnemy(data.enemy, 5);
            }
            break;
        case "shadow":
            // Multiply damage in darkness.
            if(KinkyDungeonFlags.get("DLSB_HexedBlade") && (KinkyDungeonBrightnessGet(KinkyDungeonPlayerEntity.x, KinkyDungeonPlayerEntity.y) <= 1.5 || KinkyDungeonBrightnessGet(data.enemy.x, data.enemy.y) <= 1.5)){
                spellweaverBuff.power *= 1.5;
                KinkyDungeonPlaySound(KinkyDungeonRootDirectory + "Audio/" + "Fwoosh" + ".ogg", undefined, undefined);
            }
            break;
        case "knowledge":
            break;
        case "stealth":
            if(KinkyDungeonFlags.get("DLSB_HexedBlade")){
                // If the target is unaware, SHRED THEM.
                if(!data.enemy.aware){
                    spellweaverBuff.power *= 3;
                    KinkyDungeonPlaySound(KinkyDungeonRootDirectory + "Audio/" + "Fwoosh" + ".ogg", undefined, undefined);
                }
            }
            break;
        case "physics":
            // Give a stack of quickness.
            if(KinkyDungeonFlags.get("DLSB_HexedBlade")){
                KinkyDungeonApplyBuffToEntity(KinkyDungeonPlayerEntity, {
                    id: "DLSB_HexedBlade_Quickness",
                    type: "Quickness",
                    duration: 1,
                    power: 1,
                    endSleep: true,
                    currentCount: -1,
                    maxCount: 3,
                    tags: ["quickness", "move", "attack", "cast"],
                });
            }
            break;
        case "summon":
            // Summon a temporary friend with a cool hat.
            if(KinkyDungeonFlags.get("DLSB_HexedBlade")){
                let point = KinkyDungeonGetNearbyPoint(data.enemy.x, data.enemy.y, true, undefined, true);
                if (point) {
                    let Enemy = KinkyDungeonGetEnemyByName("DLSB_HexedAlly");
                    KDAddEntity({
                        summoned: true,
                        rage: Enemy.summonRage ? 9999 : undefined,
                        Enemy: Enemy,
                        id: KinkyDungeonGetEnemyID(),
                        x: point.x,
                        y: point.y,
                        hp: (Enemy.startinghp) ? Enemy.startinghp : Enemy.maxhp,
                        movePoints: 0,
                        attackPoints: 0,
                        lifetime: 20,
                        maxlifetime: 20,
                    });
                }
            // Summon a basic friend, no cool hat. :c
            }else{
                let point = KinkyDungeonGetNearbyPoint(data.enemy.x, data.enemy.y, true, undefined, true);
                if (point) {
                    let Enemy = KinkyDungeonGetEnemyByName("DLSB_SpellweaverAlly");
                    KDAddEntity({
                        summoned: true,
                        rage: Enemy.summonRage ? 9999 : undefined,
                        Enemy: Enemy,
                        id: KinkyDungeonGetEnemyID(),
                        x: point.x,
                        y: point.y,
                        hp: (Enemy.startinghp) ? Enemy.startinghp : Enemy.maxhp,
                        movePoints: 0,
                        attackPoints: 0,
                        lifetime: 15,
                        maxlifetime: 15,
                    });
                }
            }
            break;
        case "e_hairpin":           // Blinds the target.
            KDBlindEnemy(data.enemy, 5);
            break;
    }

    let spellweaverDmg  = spellweaverBuff?.power + bonusDamage;
    let spellweaverCrit = spellweaverBuff?.DLSB_Spellweaver_Crit;

    // Handle the weapon type upgrades here.
    if(KinkyDungeonFlags.get("DLSB_Blademistress")){//KinkyDungeonFlags.get("DLSB_Nightblade")){
        //console.log(KinkyDungeonPlayerDamage)

        // Change crit modifier if player has Melee Mastery
        // > Instead of reading KinkyDungeonPlayerDamage.crit, use the actually modified value.
        // > Might backfire horrifically with Precise Critical.
        let playerAcc = KinkyDungeonGetEvasion();
		let playerCrit = KinkyDungeonGetCrit(playerAcc, KinkyDungeonPlayerDamage, undefined, KinkyDungeonPlayerDamage);

        let critWeaponValid = KinkyDungeonPlayerDamage?.light
            //|| !KinkyDungeonPlayerDamage?.massive && !KinkyDungeonPlayerDamage?.heavy
            || KinkyDungeonPlayerDamage.events && KinkyDungeonPlayerDamage.events.find((someEvent) => someEvent.type == "ChangeDamageVulnerable")

        if(critWeaponValid && playerCrit > spellweaverCrit){
            spellweaverCrit = playerCrit;
        }
    }
    if(KinkyDungeonFlags.get("DLSB_Blademistress") && !arcaneArchery){
        let heavyTags = 0;
        if(KinkyDungeonPlayerDamage?.clumsy){heavyTags++}
        if(KinkyDungeonPlayerDamage?.massive){heavyTags++}
        if(KinkyDungeonPlayerDamage?.heavy){heavyTags++}
        if(KinkyDungeonPlayerDamage?.tags && KinkyDungeonPlayerDamage?.tags.includes("DLSE_Colossal")){heavyTags++}
        if(heavyTags){spellweaverDmg += heavyTags * 0.5}
    }
    // Nerf damage dealt if arcane archery
    if(arcaneArchery){spellweaverDmg *= DLSB_ARCANEARCHERY_PENALTY}

    // Obtain all important stats from the buff itself.
    KinkyDungeonDamageEnemy(data.enemy, {
        type:       spellweaverBuff.DLSB_Spellweaver_Type,     //spellweaverType,
        damage:     spellweaverDmg,
        time:       spellweaverBuff?.DLSB_Spellweaver_Time,
        chance:     1,
        crit:       spellweaverCrit,
        bind:       spellweaverBuff?.DLSB_Spellweaver_Bind,
        distract:   spellweaverBuff?.DLSB_Spellweaver_Distract,
        bindType:   spellweaverBuff?.DLSB_Spellweaver_BindType,
        addBind:    spellweaverBuff?.DLSB_Spellweaver_AddBind,
        bindEff:    spellweaverBuff?.DLSB_Spellweaver_BindEff,
    }, false, e.power < 0.5, {name:"DLSB_Spellweaver", DLSB_SpellweaverBuff: spellweaverBuff}, undefined, KinkyDungeonPlayerEntity);

    // Spawn Effect Tiles if there is a tile to spawn.
    if(spellweaverBuff?.DLSB_Spellweaver_Tile_Kind){
        KDCreateAoEEffectTiles(data.targetX, data.targetY, {
            name:       spellweaverBuff.DLSB_Spellweaver_Tile_Kind,
            duration:   spellweaverBuff.DLSB_Spellweaver_Tile_Dur,
        },
        spellweaverBuff?.DLSB_Spellweaver_Tile_DurMod,
        spellweaverBuff.DLSB_Spellweaver_Tile_AoE,
        null,
        spellweaverBuff?.DLSB_Spellweaver_Tile_Density);
    }

    // Consume the buff.
    // KinkyDungeonExpireBuff(KinkyDungeonPlayerEntity, KDGameData.DollLia.Spellblade.spellweaver[0])
    // KDGameData.DollLia.Spellblade.spellweaver.shift();

    // Arcane Synergy
    if(KDHasSpell("DLSB_ArcaneSynergy")){
        // If we have the buff, tick it up by 1.
        if(KDEntityHasBuff(KinkyDungeonPlayerEntity,"DLSB_ArcaneSynergy") && KinkyDungeonFlags.get("DLSB_SpellweaverQueue")){
            KinkyDungeonPlayerBuffs.DLSB_ArcaneSynergy.DLSB_AS_Stacks = 2;
            KinkyDungeonPlayerBuffs.DLSB_ArcaneSynergy.text = "x2";
        // If we don't have the buff, grant it.
        }else if (!KDEntityHasBuff(KinkyDungeonPlayerEntity,"DLSB_ArcaneSynergy")){
            KinkyDungeonApplyBuffToEntity(KinkyDungeonPlayerEntity, {
                id:                         "DLSB_ArcaneSynergy", 
                type:                       "DLSB_ArcaneSynergy",
                power:                      0.75,
                duration:                   9999,
                infinite:                   true, 
                aura:                       KDBaseLightBlue, 
                buffSprite:                 true,
                // Only add stacks if we need them.
                DLSB_AS_Stacks:             1,
            });
        }
    }
}