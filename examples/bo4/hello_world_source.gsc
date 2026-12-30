#using scripts\core_common\callbacks_shared;
#using scripts\core_common\system_shared;

#namespace hello_world;

function autoexec __init__system__()
{
    system::register( "hello_world", &__init__, undefined, undefined );
}

function __init__()
{
    callback::on_spawned( &on_player_spawned );
}

function on_player_spawned()
{
    self endon( "disconnect" );
    wait 1;
    self iPrintLnBold( "Hello World!" );
}
