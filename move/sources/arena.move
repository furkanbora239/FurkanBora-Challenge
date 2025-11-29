module challenge::arena;

use challenge::hero::Hero;
use sui::event;
use sui::object::delete;

// ========= STRUCTS =========

public struct Arena has key, store {
    id: UID,
    warrior: Hero,
    owner: address,
}

// ========= EVENTS =========

public struct ArenaCreated has copy, drop {
    arena_id: ID,
    timestamp: u64,
}

public struct ArenaCompleted has copy, drop {
    winner_hero_id: ID,
    loser_hero_id: ID,
    timestamp: u64,
}

// ========= FUNCTIONS =========

public fun create_arena(hero: Hero, ctx: &mut TxContext) {
    // TODO: Create an arena object
    // Hints:
    // Use object::new(ctx) for unique ID
    // Set warrior field to the hero parameter
    // Set owner to ctx.sender()
    let myArena = Arena {
        id: object::new(ctx),
        warrior: hero,
        owner: ctx.sender(),
    };

    // TODO: Emit ArenaCreated event with arena ID and timestamp (Don't forget to use ctx.epoch_timestamp_ms(), object::id(&arena))
    event::emit({
        ArenaCreated { arena_id: object::id(&myArena), timestamp: ctx.epoch_timestamp_ms() }
    });
    transfer::share_object(myArena);
}

#[allow(lint(self_transfer))]
public fun battle(hero: Hero, arena: Arena, ctx: &mut TxContext) {
    // TODO: Implement battle logic
    // Hints:
    // Destructure arena to get id, warrior, and owner
    let Arena {
        id,
        warrior,
        owner,
    } = arena;
    // TODO: Compare hero.hero_power() with warrior.hero_power()
    // Hints:
    // If hero wins: both heroes go to ctx.sender()
    // If warrior wins: both heroes go to battle place owner
    // TODO:  Emit ArenaCompleted event with winner/loser IDs (Don't forget to use object::id(&warrior) or object::id(&hero) ).
    // Hints:
    // You have to emit this inside of the if else statements
    if (hero.hero_power() > warrior.hero_power()) {
        event::emit({
            ArenaCompleted {
                winner_hero_id: object::id(&hero),
                loser_hero_id: object::id(&warrior),
                timestamp: ctx.epoch_timestamp_ms(),
            }
        });
        transfer::public_transfer(hero, ctx.sender());
        transfer::public_transfer(warrior, ctx.sender());
        //sendHeros(ctx.sender(), &mut vector[warrior, hero]);
    } else {
        event::emit({
            ArenaCompleted {
                winner_hero_id: object::id(&warrior),
                loser_hero_id: object::id(&hero),
                timestamp: ctx.epoch_timestamp_ms(),
            }
        });
        transfer::public_transfer(hero, owner);
        transfer::public_transfer(warrior, owner);
        //sendHeros(owner, &mut vector[warrior, hero]);
    };
    // TODO: Delete the battle place ID
    id.delete();
}

// fun sendHeros(winner: address, heros: &mut vector<Hero>) {
//     let len = vector::length(heros);
//     let mut i = 0;
//     while (i < len) {
//         let x: Hero = vector::pop_back(heros);
//         transfer::public_transfer(x, winner);
//         i = i + 1;
//     }
// }
