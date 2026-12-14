 //////////////////////////////////////////////////////
// DLSB - Doll.Lia's Spellblade Class               //
// Use DLSB_ as the prefix for any new content.     //
//////////////////////////////////////////////////////
 
// File contains raw data for Spellweaver functionality that was clogging the main file.
 

 KDAddEvent(KDEventMapBuff, "playerAttack", "DLSB_Spellweaveeeeee", (e, buff, entity, data) => {

    console.log("BUFF ATTACK EVENT CALLED!")

    // if(KinkyDungeonFlags.get("DLSB_HexedBlade") && data.enemy
    //         && (KinkyDungeonIsSlowed(data.enemy) || data.enemy.bind > 0 || (data.enemy.buffs && data.enemy.buffs.Drenched))
    //     ){
    //         // Damage the enemy as if using an ElementalEffect event.
    //         KinkyDungeonDamageEnemy(data.enemy, {
    //             type: "ice",
    //             damage: 0,
    //             time: 6,
    //             // bind: 0,
    //             // distract: null,
    //             // addBind: false,
    //             // bindType: null,
    //         }, false, e.power < 0.5, undefined, undefined, KinkyDungeonPlayerEntity);
    //     }
});
 
