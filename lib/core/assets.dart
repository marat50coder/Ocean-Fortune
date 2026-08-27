class Assets {
  Assets._();

  static const extra = 'assets/Ocean_Fortune_additional_assets';
  static const play = 'assets/Ocean_Fortune_gameplay_assets';
  static const sprites = 'assets/sprites';

  static const loadingH = '$extra/Horizontal_Loading_Screen.webp';
  static const loadingV = '$extra/Vertical_Loading_Screen.webp';
  static const noWifiH = '$extra/Horizontal_Nowifi_Screen.webp';
  static const noWifiV = '$extra/Vertical_Nowifi_Screen.webp';
  static const notifyH = '$extra/Horizontal_Notifications_Screen.webp';
  static const notifyV = '$extra/Vertical_Notifications_Screen.webp';
  static const logo = '$sprites/logo.png';

  static const bgCoastal = '$play/Coastal_Ocean_Background_asset.webp';
  static const bgCoral = '$play/Coral_Reef_Background_asset.webp';
  static const bgDeep = '$play/Deep_Ocean_Background_asset.webp';
  static const bgArchipelago = '$play/Sunken_Archipelago_Background_asset.webp';
  static const bgHarbor = '$play/Main_Harbor_asset.webp';
  static const oceanMap = '$sprites/ocean_map.png';

  static const fisherman = '$sprites/fisherman.png';
  static const boatMain = '$sprites/boat_main.png';
  static const boat1 = '$sprites/boat_1.png';
  static const boat2 = '$sprites/boat_2.png';
  static const boat3 = '$sprites/boat_3.png';
  static const giant = '$sprites/monster_giant.png';
  static const lift = '$sprites/lift_device.png';
  static const anchor = '$sprites/anchor.png';
  static const statue = '$sprites/statue.png';
  static const sunkenShip = '$sprites/sunken_ship.png';
  static const sunkenBoat = '$sprites/sunken_boat.png';
  static const rockLarge = '$sprites/rock_large.png';
  static const treasureMap = '$sprites/treasure_map.png';
  static const chestGolden = '$sprites/chest_golden.png';
  static const artifactAncient = '$sprites/artifact_ancient.png';

  static const buoys = [
    '$sprites/buoy_standard.png',
    '$sprites/buoy_deep.png',
    '$sprites/buoy_treasure.png',
    '$sprites/buoy_guard.png',
  ];

  static const nets = [
    '$sprites/net_1.png',
    '$sprites/net_2.png',
    '$sprites/net_3.png',
  ];

  static const npcs = [
    '$sprites/npc_1.png',
    '$sprites/npc_2.png',
    '$sprites/npc_3.png',
    '$sprites/npc_4.png',
  ];

  static const corals = [
    '$sprites/coral_1.png',
    '$sprites/coral_2.png',
    '$sprites/coral_3.png',
    '$sprites/coral_4.png',
  ];

  static const seaweed = [
    '$sprites/seaweed_set_1.png',
    '$sprites/seaweed_set_2.png',
    '$sprites/seaweed_set_3.png',
    '$sprites/seaweed_set_4.png',
  ];

  static const plants = [
    '$sprites/underwater_plant_set_1.png',
    '$sprites/underwater_plant_set_2.png',
    '$sprites/underwater_plant_set_3.png',
    '$sprites/underwater_plant_set_4.png',
  ];

  static const rocks = [
    '$sprites/underwater_rocks_set_1.png',
    '$sprites/underwater_rocks_set_2.png',
    '$sprites/underwater_rocks_set_3.png',
    '$sprites/underwater_rocks_set_4.png',
  ];

  static const debris = [
    '$sprites/underwater_debris_set_1.png',
    '$sprites/underwater_debris_set_2.png',
    '$sprites/underwater_debris_set_3.png',
    '$sprites/underwater_debris_set_4.png',
  ];

  static List<String> get bootImages => [
        loadingH,
        loadingV,
        logo,
        bgHarbor,
        fisherman,
        boatMain,
        oceanMap,
      ];

  static List<String> get gameplayImages => [
        bgCoastal,
        bgCoral,
        bgDeep,
        bgArchipelago,
        ...buoys,
        ...nets,
        boat1,
        boat2,
        boat3,
        giant,
        lift,
        statue,
        sunkenShip,
        sunkenBoat,
        rockLarge,
        chestGolden,
        artifactAncient,
        '$sprites/fish_blue_tang.png',
        '$sprites/fish_clown.png',
        '$sprites/fish_tuna.png',
        '$sprites/fish_yellow_tang.png',
        '$sprites/fish_stripe.png',
        '$sprites/fish_puffer.png',
        '$sprites/fish_barracuda.png',
        '$sprites/fish_purple.png',
        '$sprites/fish_cosmic.png',
        '$sprites/fish_golden.png',
        '$sprites/fish_crystal.png',
        '$sprites/fish_runic.png',
        '$sprites/chest_wood.png',
        '$sprites/chest_nautical.png',
        '$sprites/chest_royal.png',
        '$sprites/chest_sunken.png',
        '$sprites/artifact_compass.png',
        '$sprites/artifact_idol.png',
        '$sprites/artifact_chalice.png',
        '$sprites/artifact_medallion.png',
        '$sprites/res_pearl.png',
        '$sprites/res_shell.png',
        '$sprites/res_crystal.png',
        '$sprites/res_coral.png',
        '$sprites/monster_angler.png',
        '$sprites/monster_crab.png',
        '$sprites/monster_kraken.png',
        '$sprites/monster_eel.png',
        '$sprites/monster_serpent.png',
        '$sprites/monster_turtle.png',
        '$sprites/monster_spiny.png',
        '$sprites/monster_octopus.png',
        ...corals,
        ...seaweed,
        ...plants,
        ...rocks,
      ];
}

class Sfx {
  Sfx._();
  static const _p = 'Ocean_Fortune_sounds_assets';
  static const click = '$_p/Button_Click_asset.mp3';
  static const menuOpen = '$_p/Menu_Open_asset.mp3';
  static const menuClose = '$_p/Menu_Close_asset.mp3';
  static const reward = '$_p/Reward_asset.mp3';
  static const complete = '$_p/Level_Complete_asset.mp3';
  static const failed = '$_p/Level_Failed_asset.mp3';
  static const upgrade = '$_p/Boat_Upgrade_asset.mp3';
  static const fish = '$_p/Fish_Caught_asset.mp3';
  static const rare = '$_p/Rare_Fish_Found_asset.mp3';
  static const chest = '$_p/Treasure_Chest_Found_asset.mp3';
  static const zone = '$_p/Fishing_Zone_Created_asset.mp3';
  static const monster = '$_p/Monster_Encounter_asset.mp3';
  static const buoyDown = '$_p/Buoy_Destroyed_asset.mp3';
}

class Urls {
  static const privacy = 'https://oceannfortune.store/privacy-policy.html';
  static const support = 'https://oceannfortune.store/support.html';
}
