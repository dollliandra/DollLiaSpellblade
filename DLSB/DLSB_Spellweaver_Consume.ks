 //////////////////////////////////////////////////////
// DLSB - Doll.Lia's Spellblade Class               //
// Use DLSB_ as the prefix for any new content.     //
//////////////////////////////////////////////////////
 
// File contains raw data for Spellweaver functionality that was clogging the main file.
 

//  KDAddEvent(KDEventMapBuff, "playerAttack", "DLSB_Spellweaveeeeee", (e, buff, entity, data) => {

//     console.log("BUFF ATTACK EVENT CALLED!")

//     // if(KinkyDungeonFlags.get("DLSB_HexedBlade") && data.enemy
//     //         && (KinkyDungeonIsSlowed(data.enemy) || data.enemy.bind > 0 || (data.enemy.buffs && data.enemy.buffs.Drenched))
//     //     ){
//     //         // Damage the enemy as if using an ElementalEffect event.
//     //         KinkyDungeonDamageEnemy(data.enemy, {
//     //             type: "ice",
//     //             damage: 0,
//     //             time: 6,
//     //             // bind: 0,
//     //             // distract: null,
//     //             // addBind: false,
//     //             // bindType: null,
//     //         }, false, e.power < 0.5, undefined, undefined, KinkyDungeonPlayerEntity);
//     //     }
// });
 



KDAddEvent(KDEventMapSpell, "playerCast", "DLSB_Spellweaver_Spellfletching", (e, spell, data) => {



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
    console.log("PLAYER ATTACK")
    console.log(e)
    console.log(spell)
    console.log(data)

    let arcaneArchery = KinkyDungeonFlags.get("DLSB_ArcaneArchery") && data?.bullet && data.bullet.bullet?.name.match(/Arrow/)

    if (
        // 1.) NOT a Bullet, or delivered by an acceptable bullet
        (!data.bullet || e.bullet
        || (data?.bullet && data.bullet.bullet?.name == "SagittaBolt") || arcaneArchery
        )
        // 3.) General Stuff
        && !data.miss && !data.disarm && data.targetX && data.targetY && data.enemy && KDHostile(data.enemy)
        // Require the use of a weapon, OR Brawler perk, OR it's an arcane arrow.
        && ((KinkyDungeonPlayerDamage.name && KinkyDungeonPlayerDamage.name != "Unarmed") || KinkyDungeonStatsChoice.get("Brawler") || arcaneArchery)
    ){
        // Check that we are using a melee weapon
        if (KDCheckPrereq(null, e.prereq, e, data)) {
            // Do we have a buff?
            if(KDGameData.DollLia.Spellblade.spellweaver[0]){
                // Handle special case events before attack.
                switch(KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]].DLSB_Spellweaver_SpellTag){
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
                    case "air":
                        if(KinkyDungeonFlags.get("DLSB_HexedBlade")){
                            let air_e = {power: 0.8, dist: 1.0}
                            // Just call the Knockback function. Kinda weird solution, but it works!
                            KDEventMapWeapon.playerAttack["Knockback"](air_e, null, data)
                        }
                        break;
                    case "light":
                        if(KinkyDungeonFlags.get("DLSB_HexedBlade")){
                            // Stun the enemy if already blind
                            if(data.enemy.blind){
                                // Damage the enemy as if using an ElementalEffect event.
                                KinkyDungeonDamageEnemy(data.enemy, {
                                    type: "stun",
                                    damage: 0,
                                    time: 2,
                                    // bind: 0,
                                    // distract: null,
                                    // addBind: false,
                                    // bindType: null,
                                }, false, e.power < 0.5, undefined, undefined, KinkyDungeonPlayerEntity);
                            }
                            KDBlindEnemy(data.enemy, 5);
                        }
                        break;
                    case "shadow":
                        // Multiply damage in darkness.
                        if(KinkyDungeonFlags.get("DLSB_HexedBlade") && (KinkyDungeonBrightnessGet(KinkyDungeonPlayerEntity.x, KinkyDungeonPlayerEntity.y) <= 1.5 || KinkyDungeonBrightnessGet(data.enemy.x, data.enemy.y) <= 1.5)){
                            KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]].power *= 1.5;
                            KinkyDungeonPlaySound(KinkyDungeonRootDirectory + "Audio/" + "Fwoosh" + ".ogg", undefined, undefined);
                        }
                        break;
                    case "knowledge":
                        break;
                    case "stealth":
                        if(KinkyDungeonFlags.get("DLSB_HexedBlade")){
                            // If the target is unaware, SHRED THEM.
                            if(!data.enemy.aware){
                                KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]].power *= 3;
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

                let spellweaverDmg  = KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]]?.power;
                let spellweaverCrit = KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]]?.DLSB_Spellweaver_Crit;

                // Handle the weapon type upgrades here.
                if(KinkyDungeonFlags.get("DLSB_Blademistress")){//KinkyDungeonFlags.get("DLSB_Nightblade")){
                    //console.log(KinkyDungeonPlayerDamage)

                    // Change crit modifier if weapon is light.
                    if(KinkyDungeonPlayerDamage?.light && KinkyDungeonPlayerDamage?.crit){
                        if(KinkyDungeonPlayerDamage.crit > spellweaverCrit){
                            spellweaverCrit = KinkyDungeonPlayerDamage.crit;
                        }
                    }
                }
                if(KinkyDungeonFlags.get("DLSB_Blademistress")){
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
                    type:       KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]].DLSB_Spellweaver_Type,     //spellweaverType,
                    damage:     spellweaverDmg,
                    time:       KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]]?.DLSB_Spellweaver_Time,
                    chance:     1,
                    crit:       spellweaverCrit,
                    bind:       KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]]?.DLSB_Spellweaver_Bind,
                    distract:   KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]]?.DLSB_Spellweaver_Distract,
                    bindType:   KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]]?.DLSB_Spellweaver_BindType,
                    addBind:    KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]]?.DLSB_Spellweaver_AddBind,
                    bindEff:    KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]]?.DLSB_Spellweaver_BindEff,
                }, false, e.power < 0.5, {name:"DLSB_Spellweaver"}, undefined, KinkyDungeonPlayerEntity);

                // Spawn Effect Tiles if there is a tile to spawn.
                if(KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]]?.DLSB_Spellweaver_Tile_Kind){
                    KDCreateAoEEffectTiles(data.targetX, data.targetY, {
                        name:       KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]].DLSB_Spellweaver_Tile_Kind,
                        duration:   KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]].DLSB_Spellweaver_Tile_Dur,
                    },
                    KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]]?.DLSB_Spellweaver_Tile_DurMod,
                    KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]].DLSB_Spellweaver_Tile_AoE,
                    null,
                    KinkyDungeonPlayerBuffs[KDGameData.DollLia.Spellblade.spellweaver[0]]?.DLSB_Spellweaver_Tile_Density);
                }

                // Consume the buff.
                KinkyDungeonExpireBuff(KinkyDungeonPlayerEntity, KDGameData.DollLia.Spellblade.spellweaver[0])
                KDGameData.DollLia.Spellblade.spellweaver.shift();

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
        }
    }
}