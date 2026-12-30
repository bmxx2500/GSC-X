// Hello World for local multiplayer and zombies in Call of Duty: WWII.
// It checks the players itself, so it does not rely on any event names.

// Loaders differ in which of these they call, so both lead to the same place.
main()
{
    start();
}

init()
{
    start();
}

start()
{
    if ( isdefined( level.hello_started ) )
        return;

    level.hello_started = true;
    level thread watch_players();
}

watch_players()
{
    while ( true )
    {
        foreach ( player in getentarray( "player", "classname" ) )
        {
            if ( !isalive( player ) )
                player.hello_shown = undefined; // greet them again after they respawn
            else if ( !isdefined( player.hello_shown ) )
            {
                player.hello_shown = true;
                player thread say_hello();
            }
        }

        wait 0.5;
    }
}

say_hello()
{
    wait 1;

    if ( isdefined( self ) )
        self iprintlnbold( "Hello World!" );
}
