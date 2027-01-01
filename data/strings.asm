str: {
    .null:
        db !msg_end
        
    .controls:
        db "A ---- queue action", !msg_newline
        db "       carry out action", !msg_newline
        db "       interact with $", !msg_newline
        db "B ---- deselct action", !msg_newline
        db "X ---- see scene description", !msg_newline
        db "Y ---- see this message", !msg_newline
        db "L ---- see about box", !msg_newline
        db "Dpad - move cursor", !msg_newline
        db !msg_end
    
    .about:
        db "sfct, adventure in 64k", !msg_newline
        db "game by neen, 2026-7", !msg_newline
        db !msg_end
    
    .clear:
        db "                              ", !msg_newline
        db "                              ", !msg_newline
        db "                              ", !msg_newline
        db "                              ", !msg_newline
        db "                              ", !msg_newline
        db "                              ", !msg_newline
        db "                              ", !msg_newline
        db "                              ", !msg_newline
        db !msg_end
    
    .full:
        db "==============================", !msg_newline
        db "==============================", !msg_newline
        db "==============================", !msg_newline
        db "==============================", !msg_newline
        db "==============================", !msg_newline
        db "==============================", !msg_newline
        db "==============================", !msg_newline
        db "==============================", !msg_newline
        db !msg_end
    
    .speak_failure:
        db "you cannot speak to this,", !msg_newline
        db "unfortunately.", !msg_newline
        db !msg_end
    
    .castle:
        db "you are standing before a myst", !msg_newline
        db "-erious castle. you do not re-", !msg_newline
        db "member how you got here. the", !msg_newline
        db "sky around you is wide open,", !msg_newline
        db "and the sun is very large and ", !msg_newline
        db "visible in the sky. perhaps", !msg_newline
        db "you should go inside? there is", !msg_newline
        db "also a lone tree nearby.", !msg_newline
        db !msg_end
    
    .castlespeak:
        db "you ask the castle why you are", !msg_newline
        db "here.", !msg_newline
        db "in reply, the bricks on the", !msg_newline
        db "exterior walls begin to shift,", !msg_newline
        db "and soon you can make out the", !msg_newline
        db "shape of a tree.", !msg_newline
        db !msg_newline
        db "what could it mean by this?", !msg_newline
        db !msg_end
    
    .dragon:
        db "you have discovered that some-", !msg_newline
        db "-thing else does in fact exist", !msg_newline
        db "it is the terrifying", !msg_newline
        db "          VOIDDRAGON", !msg_newline
        db "and there is no escape from", !msg_newline
        db "its indescribable horror", !msg_newline
        db "           ~~ THE END ~~", !msg_newline     ;probably a better ending card
        
        db !msg_end
        
    .dragonspeak:
        db "you speak words in the void,", !msg_newline
        db "but the swirling indistinct", !msg_newline
        db "groaning sound coming from the", !msg_newline
        db "VOIDDRAGON does not seem to", !msg_newline
        db "change. if it speaks your lang", !msg_newline
        db "guage at all, it does not seem", !msg_newline
        db "interested in talking with you", !msg_newline
        db !msg_end
    
    .tree:
        db "this tree must be incredibly", !msg_newline
        db "old. you recognize this as a", !msg_newline
        db "wych elm, a type of tree that ", !msg_newline
        db "is said to have immense power.", !msg_newline
        db "there are ancient texts that", !msg_newline
        db "mention being able to harness ", !msg_newline
        db "this magic. you cannot curren-", !msg_newline
        db "-tly recall any details.", !msg_newline
        db !msg_end
    
    .treespeak:
        db "you ask the tree why you are", !msg_newline
        db "here.", !msg_newline
        db "hearing your question, you see", !msg_newline
        db "a huge witch hat poke out from", !msg_newline
        db "behind the grass nearby.", !msg_newline
        db !msg_waitforbutton
        db !msg_clear_cursor_action
        db !msg_reset_scrolls
        db !msg_changescene : dw scenedef_treewitch
        db !msg_end
        
    .treewitch:
        db "description of treewitch scene", !msg_newline
        db !msg_end
        
    .treewitchspeak:
        db "'you should climb this tree',", !msg_newline
        db "she says, giggling a bit.", !msg_newline
        db "reply", !msg_newline
        db !msg_waitforscroll
        
        ;choice box
        
        db " *climb the tree"
        db !msg_newline
        db !msg_newline
        db " *refuse"
        db !msg_newline
        db !msg_newline
        db " *press for more information"
        db !msg_choice, $02 ;zero indexed, number of results
        ;list of possible result locations to jump to
        dw ..climb, ..dont, ..press
        
        ..press:
            db "'you should go ask the puddle", !msg_newline
            db "of blood on the floor in the", !msg_newline
            db "first room of the castle',", !msg_newline
            db "she says, taunting you.", !msg_newline
            db "'tell her Eldra sent you.'", !msg_newline
            db !msg_jump : dw ..end
        
        ..climb:
            db "text for climbing tree.", !msg_newline
            db "probably a lot of text,", !msg_newline
            db "really go nuts here", !msg_newline
            ;db !msg_waitforscroll
            db !msg_waitforbutton
            db !msg_clear_cursor_action
            db !msg_reset_scrolls
            ;db !msg_jump : dw ..end
            db !msg_changescene : dw scenedef_island
        
        ..dont:
            db "text for not climbing tree"
            ;db !msg_jump : dw ..end
        
        ..end:
            db !msg_waitforbutton
            db !msg_clear_cursor_action
            db !msg_reset_scrolls
            db !msg_end
    
    .ooze:
        db "there is a disgusting red ooze", !msg_newline
        db "in this room. the floor of", !msg_newline
        db "this forechamber is made of da", !msg_newline
        db "-rk planks of unknown wood.   ", !msg_newline
        db "the oozing substance is likely", !msg_newline
        db "flowing between the planks and", !msg_newline
        db "ending up in a cellar which is", !msg_newline
        db "under this room.", !msg_newline
        db !msg_waitforscroll
        db "all of the doors in this hall", !msg_newline
        db "are locked.", !msg_newline
        db !msg_waitforbutton
        db !msg_clear_cursor_action
        db !msg_reset_scrolls
        db !msg_end
        
    .oozespeak:
        db "you speak to the ooze.", !msg_newline
        db "reacting to your question,", !msg_newline
        db "the ooze slowly starts forming", !msg_newline
        db "into...", !msg_newline
        db !msg_waitforscroll
        ;db !msg_waitforbutton
        db !msg_clear_cursor_action
        db !msg_reset_scrolls
        db !msg_changescene : dw scenedef_elated
        db !msg_end
    
    .island:
        db "from this vantage point, you", !msg_newline
        db "can see the castle, the tree,", !msg_newline
        db "and whatever strange fog lies", !msg_newline
        db "beneath this evidently solitar", !msg_newline
        db "-y island. nothing else is", !msg_newline
        db "visible, and indeed, you are  ", !msg_newline
        db "not certain that anything else", !msg_newline
        db "exists.", !msg_newline   ;previously said "the end"
        db !msg_end
        
    .islandspeak:
        db "no one can hear you.", !msg_newline
        db !msg_end
        
    .sisters:
        db "you recognize these two beings", !msg_newline
        db "as members of a race of spell-", !msg_newline
        db "casting elm-witches. they usu-", !msg_newline
        db "ally inhabit the area near by ", !msg_newline
        db "wych elms. understanding the  ", !msg_newline
        db "nature of reality when elm ", !msg_newline
        db "witches are present is not ", !msg_newline
        db "always possible. ", !msg_newline
        db !msg_end
        
    .sistersspeak:
        db "you ask the elm-witches about", !msg_newline
        db "the tree that's nearby. the", !msg_newline
        db "left witch answers:", !msg_newline
        db "'don't talk to the tree :]'", !msg_newline
        db "the right witch answers you", !msg_newline
        db "by reciting a poem", !msg_newline
        db !msg_waitforscroll
        
        db !msg_newline
        db !msg_newline
        db "brain tree in the yard", !msg_newline
        db "bearing fruit and leaves", !msg_newline
        db "roots are underground", !msg_newline
        db "feeding from the grieves", !msg_newline
        
        db !msg_waitforscroll
        
        db !msg_newline
        db !msg_newline
        db "the grieves are buried under- ", !msg_newline
        db "ground, surrounded by the dirt", !msg_newline
        db "comprised of many different th", !msg_newline
        db "-ings like love and fear, hurt", !msg_newline
        
        db !msg_waitforscroll
        
        db !msg_newline
        db !msg_newline
        db "when the grieves have decomp-", !msg_newline
        db "osed, there's nothing that re-", !msg_newline
        db "mains. except components are  ", !msg_newline
        db "reused for art and growth of", !msg_newline
        db "brain.", !msg_newline
        
        db !msg_waitforscroll
        
        db !msg_newline
        db !msg_newline
        db "the brain can grow up", !msg_newline
        db "outwardly as far as eyes can", !msg_newline
        db "see. branches need trim and", !msg_newline
        db "prune to stay up properly", !msg_newline
        
        db !msg_waitforscroll
        
        db !msg_newline
        db !msg_newline
        db "thoughtfruit sprouts out natur", !msg_newline
        db "-ally, right there on the tree", !msg_newline
        db "they can be picked and eaten", !msg_newline
        db "whole, long as they are green.", !msg_newline
        
        db !msg_waitforscroll
        
        db !msg_newline
        db !msg_newline
        db "rotten thoughts fall off the", !msg_newline
        db "tree and tumble to the ground", !msg_newline
        db "their usefulness can be obtain", !msg_newline
        db "ed with help from worms abound", !msg_newline
        
        db !msg_waitforscroll
        
        db !msg_newline
        db !msg_newline
        db "the grief of thought cannot be", !msg_newline
        db "stopped but can to us astound", !msg_newline
        db "with help and love, the tree", !msg_newline
        db "can thrive, stay planted in", !msg_newline
        db "the ground", !msg_newline
        
        db !msg_waitforbutton
        db !msg_clear_cursor_action
        db !msg_reset_scrolls
        db !msg_end
    
    .elatedspeak:
        db "'well hello there',", !msg_newline
        db "she chides at you. 'what is", !msg_newline
        db "your business in this castle?'", !msg_newline
        db !msg_waitforscroll
        db "you explain to the blood ele-", !msg_newline
        db "-mental that you do not actual", !msg_newline
        db "-ly know, and that you awoke", !msg_newline
        db "on the grass in front of the", !msg_newline
        db "castle just recently.", !msg_newline
        db !msg_waitforscroll
        db "she tilts her head and looks", !msg_newline
        db "at you quizzically.", !msg_newline
        db "'do you really expect me to ", !msg_newline
        db "believe that? no one ends up", !msg_newline
        db "here by chance. what are your", !msg_newline
        db "actual reasons for being here?'", !msg_newline
        db !msg_waitforscroll
        
        ;choice box
        
        db " *an elm-eitch sent you here"   ;0
        db !msg_newline
        db !msg_newline
        db " *insist that you don't know"   ;1
        db !msg_newline
        db "  and ask for mercy"            ;2
        db !msg_newline
        db " *lie"
        db !msg_choice, $02 ;zero indexed, number of results
        ;list of possible result locations to jump to
        dw ..result_witch, ..result_insist, ..result_lie
        
        db "'i have simply chosen the form", !msg_newline
        db "most pleasing to you', she", !msg_newline
        db "says, a smirk starting to grow", !msg_newline
        db "a bit more with every word.", !msg_newline
        db "'a giant woman made of blood!'", !msg_newline
        
        ;result area
        ..result_witch:
            db "'elm-witch? which one?', she", !msg_newline
            db "says, narrowing her gaze at", !msg_newline
            db "your eyes.", !msg_newline
            db !msg_waitforscroll
            
            db " *Adria"        ;0
            db !msg_newline
            db !msg_newline
            db " *Eldra"        ;1
            db !msg_newline
            db !msg_newline
            db " *Myrna"        ;2
            db !msg_newline
            db !msg_newline
            db " *Cyra"         ;3
            db !msg_choice, $03 ;zero indexed, number of results
            ;list of possible result locations to jump to
            dw ..result_adria, ..result_eldra, ..result_myrna, ..result_cyra
        
        ..result_adria:
            db "result_adria", !msg_newline
            db !msg_jump : dw ..end
        ..result_eldra:
            db "result_eldra", !msg_newline
            db !msg_jump : dw ..end
        ..result_myrna:
            db "result_myrna", !msg_newline
            db !msg_jump : dw ..end
        ..result_cyra:
            db "result_cyra", !msg_newline
            db !msg_jump : dw ..end
        
        ..result_insist:
            db "'hmmmmmmm...", !msg_newline
            db "luckily, i can read your mind", !msg_newline
            db "and i know you are being sin-", !msg_newline
            db "cere'. she produces a knife", !msg_newline
            db "and carves a chunk of her left", !msg_newline
            db "breast off and hands it to", !msg_newline
            db "you.", !msg_newline
            db !msg_waitforscroll
            db "you can use this to speak with", !msg_newline
            db "the dragon.", !msg_newline
            db "obtained VISCERA", !msg_newline
            db !msg_add_item : dw inv_viscera
            db "hmmmmmmmmmmmmm indeed!", !msg_newline
            db !msg_set_event, $00
            db !msg_jump : dw ..end
        
        ..result_lie:
            db !msg_waitforbutton
            db !msg_clear_cursor_action
            db !msg_reset_scrolls
            db !msg_changescene : dw scenedef_jumpscare
        
        ..end:
            db !msg_waitforbutton
            db !msg_clear_cursor_action
            db !msg_reset_scrolls
            db !msg_end
        
    
    .elated:
        db "a large woman!", !msg_newline
        db "this is a BLOOD ELEMENTAL, a", !msg_newline
        db "rare sight indeed, and a terri-", !msg_newline
        db "fying one. when she is fully", !msg_newline
        db "formed, she can hardly stand", !msg_newline
        db "in this forechamber, having", !msg_newline
        db "to stand at a slant to avoid", !msg_newline
        db "hitting her head.", !msg_newline
        db !msg_end
        
        ;lopped off
        ;db !msg_waitforscroll
        
        ;db "789", !msg_newline
        ;db "abc", !msg_newline
    
        ;db !msg_waitforbutton
        ;db !msg_clear_cursor_action
        ;db !msg_reset_scrolls
        ;db !msg_end
    
    .jumpscare:
        db "kills da fuck outta u", !msg_newline
        db "    ~~ THE END ~~", !msg_newline
        db !msg_end
        
    .jumpscarespeak:
        db "kills da fuck outta u", !msg_newline
        db "but also says something", !msg_newline
        db "    ~~ THE END ~~", !msg_newline
        db !msg_end
    
    .playfield:
        db "playfield interacted with", !msg_end
    .look:
        db "looked at object", !msg_end
    .open:
        db "open something", !msg_end
    .close:
        db "close something", !msg_end
    .take:
        db "took an object", !msg_end
    .give:
        db "gave something", !msg_end
    .move:
        db "moved to a new area", !msg_end
    
}