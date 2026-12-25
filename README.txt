        ^
        |\       KD - Spellblade Class v0.61
[///////| >====================----------
        |/               ~By Doll.Lia
        V
					
#=================================#
#              About              #
#=================================#

This mod adds the Spellblade class to Kinky Dungeon.
> Starts with 125 MP, 125 SP, and Vault.
> Starts with Spellweaver, empowering your next melee attack after casting a spell.
> Like Wizard, your first purchase of a spell school is free.

Features custom spritework drawn by Doll.Lia.


#=================================#
#              Notes              #
#=================================#

Mod Configuration Menu is included.
 > Has some important toggles if you ever run into mod conflicts.


 Player Titles are included.


Tips & Tricks:
 > Fleche and Displacement have SP costs based on your Sprint cost. These are reduced when you learn the upgrade "Athlete".
 > Displacement is useful with Bows to make distance from your enemy. Applying vulnerable with Fancy Footwork allows you land a critical arrow after.
 > Telekinesis doesn't trigger Spellweaver, but it's still useful to land hits with Spellweaver.


#=================================#
#       Spellweaver Effects       #
#=================================#

By default, Spellweaver adds flat damage to your next weapon attack. Binding schools add binding too.
 > Learn Hexblade to unlock the bonus effects below.

Hexblade Effects:
   -----------
Generic         - Additional arcane damage.
Fire            - Additional fire damage.
Lightning       - Makes target and a nearby enemy conductive before hit, causing a chain lightning strike.
Air             - Knockback. Deals 50% more damage if target hits a wall.
Ice             - Freezes a slowed target.
Water           - Applies vine restraints if the target is drenched.
Earth           - Additional earth damage, slows the target, and grants/extends Stoneskin by 4 turns.

Rope            - Rope restraints.
Leather         - Leather restraints.
Metal           - Metal restraints.
Latex (Slime)   - Slime restraints.
Latex (Solid)   - Latex restraints.
Physics         - Adds a stack of Quickness.
Summoning       - Summon a temporary familiar.
Telekinesis     - N/A

Light           - Heal 15 WP. Excess healing is converted into bonus damage.
Shadow          - 50% bonus damage in shadow.
Obscurity       - 20 damage, tripled versus unaware.
Enchantment     - TBD (School is incomplete at time of mod creation)
Knowledge       - If enchanted attack would crit, it super-crits instead.


Tips & Tricks:
 > Fleche and Displacement have SP costs based on your Sprint cost. These are reduced when you learn the upgrade "Athlete".
 > Displacement is useful with Bows to make distance from your enemy. Applying vulnerable with Fancy Footwork allows you land a critical arrow after.
 > Telekinesis doesn't trigger Spellweaver, but it's still useful to land hits with Spellweaver.

#========================================#
#====    Potential Mod Conflicts     ====#
#========================================#

KDTestSpellHits() - If another mod overrides this function, disable this feature in the MCM.

KDInventoryActionsDefault.weapon() - This mod wraps this function to add extra inventory options to the weapon menu.

Other mod-added spells might not be recognized properly by Spellblade. I can handle these on a case-by-case basis, but I need to know the spell.


#=================================#
#   Bug Reports & Contributions   #
#=================================#

Please use the modding-bugs forum channel in the Kinky Dungeon discord to report bugs, or alternatively, the Spellweaver mod's post in the mods forum channel.

If you see a strange Spellweaver charge with question marks all over it, that means my mod didn't recognize whatever spell you used/blocked.
 > Report the spell name, please.
 > Better yet, use Ctrl + Shift + I to bring up the console, and look for my debug message that says "WEIRD SPELL ALERT".

KNOWN ISSUES:
 > Water Hexweaver doesn't conjure actual vine restraints, only fills the binding bar. Something is wrong with the "Vine" bindtype in base Kinky Dungeon.



#=========================================#
#==  Kinky Dungeon - Spellblade Class   ==#
#==       Credits & Attributions        ==#
#=========================================#

### Doll.Lia ###

1.) Spritework
* Most sprites are made using the default Aseprite palette Rosy-42.

2.) Mod Code


NOTE:
* You may use my mod code to write your own mods for Kinky Dungeon.
* You may NOT use my spritework without permission.


#===================================#
#      Strait Laced Games LLC       #
#===================================#

1.) Kinky Dungeon Source Code

2.) Original Kinky Dungeon Sprites & SFX


#=================================#
#        Code Assistance          #
#=================================#

Thank you to the KD Community for being super helpful~

* Ada18980      - Help with enemy attack detection code & sprite nearest neighbor fix.
* Enraa         - MCM base code.


#=================================#
#             Audio               #
#=================================#

DLSE_Twirl.ogg - Rotate Movement Whoosh 1 (Royalty-free)
https://pixabay.com/sound-effects/rotate-movement-whoosh-1-185335/