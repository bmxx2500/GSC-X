init()
{
    level thread on_connect();
}

on_connect()
{
    for ( ;; )
    {
        level waittill( "connected", player );
        player thread on_spawn();
    }
}

on_spawn()
{
    self endon( "disconnect" );
    for ( ;; )
    {
        self waittill( "spawned_player" );
        wait 1;
        self iPrintLnBold( "Hello World!" );
    }
}
