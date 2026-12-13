# `gcode` turns a readable multi-line string into the one-line form PrusaSlicer
# stores, with a literal \n between lines.
{ gcode }:

{
  "Creality Ender-3 S1 Plus (0.4 mm nozzle) - Copy" = {
    autoemit_temperature_commands = "0";
    bed_custom_model = "";
    bed_custom_texture = "";
    bed_shape = "5x5,295x5,295x295,5x295";
    before_layer_gcode = gcode ''
      ;BEFORE_LAYER_CHANGE
      G92 E0
      ;{layer_z}


    '';
    between_objects_gcode = "";
    binary_gcode = "0";
    color_change_gcode = "M600";
    cooling_tube_length = "5";
    cooling_tube_retraction = "91.5";
    custom_parameters_printer = "";
    default_filament_profile = ''"Generic PLA @CREALITY"'';
    default_print_profile = ''"0.16 mm OPTIMAL (0.4 mm nozzle) @CREALITY"'';
    deretract_speed = "30";
    end_gcode = gcode ''
      G1 E-2 F1800
      {if max_layer_z < max_print_height}G1 Z{z_offset+min(max_layer_z+2, max_print_height)} F600{endif}
      G1 X5 Y{print_bed_max[1]*0.85} F{travel_speed*60}
      {if max_layer_z < max_print_height-10}G1 Z{z_offset+min(max_layer_z+70, max_print_height-10)} F600{endif}
      {if max_layer_z < max_print_height*0.6}G1 Z{max_print_height*0.6} F600{endif}
      M140 S0
      M104 S0
      M107
      M84 X Y E
    '';
    extra_loading_move = "-2";
    extruder_clearance_height = "25";
    extruder_clearance_radius = "55";
    extruder_colour = "#FCE94F";
    extruder_offset = "0x0";
    gcode_flavor = "marlin";
    high_current_on_filament_swap = "0";
    host_type = "prusalink";
    inherits = "Creality Ender-3 S1 Plus (0.4 mm nozzle)";
    layer_gcode = gcode ''
      ;AFTER_LAYER_CHANGE
      ;{layer_z}
    '';
    machine_limits_usage = "emit_to_gcode";
    machine_max_acceleration_e = "5000";
    machine_max_acceleration_extruding = "1500";
    machine_max_acceleration_retracting = "1000";
    machine_max_acceleration_travel = "1500";
    machine_max_acceleration_x = "1500";
    machine_max_acceleration_y = "1500";
    machine_max_acceleration_z = "100";
    machine_max_feedrate_e = "60";
    machine_max_feedrate_x = "500";
    machine_max_feedrate_y = "500";
    machine_max_feedrate_z = "10";
    machine_max_jerk_e = "5";
    machine_max_jerk_x = "8";
    machine_max_jerk_y = "8";
    machine_max_jerk_z = "0.4";
    machine_max_junction_deviation = "0,0";
    machine_min_extruding_rate = "0";
    machine_min_travel_rate = "0";
    max_layer_height = "0.32";
    max_print_height = "300";
    min_layer_height = "0.06";
    multimaterial_purging = "140";
    nozzle_diameter = "0.4";
    nozzle_high_flow = "0";
    parking_pos_retraction = "92";
    pause_print_gcode = "M25 ; pause print";
    prefer_clockwise_movements = "0";
    print_host = "";
    printer_model = "ENDER3S1PLUS";
    printer_notes = ''Don't remove the following keywords! These keywords are used in the "compatible printer" condition of the print and filament profiles to link the particular print and filament profiles to this printer profile.\nPRINTER_VENDOR_CREALITY\nPRINTER_MODEL_ENDER3S1PLUS\nPRINTER_HAS_ULTRADETAIL'';
    printer_settings_id = "";
    printer_technology = "FFF";
    printer_variant = "0.4";
    printer_vendor = "";
    printhost_apikey = "";
    printhost_cafile = "";
    remaining_times = "0";
    retract_before_travel = "1";
    retract_before_wipe = "0%";
    retract_layer_change = "1";
    retract_length = "0.8";
    retract_length_toolchange = "1";
    retract_lift = "0.4";
    retract_lift_above = "0";
    retract_lift_below = "0";
    retract_restart_extra = "0";
    retract_restart_extra_toolchange = "0";
    retract_speed = "30";
    silent_mode = "0";
    single_extruder_multi_material = "0";
    # Heats the bed, homes, builds the bed mesh (G29) and prints a purge line; the
    # last move lifts Z while leaving the line so the nozzle does not drag it.
    start_gcode = gcode ''
      G90
      M83
      M104 S{is_nil(idle_temperature[0]) ? 150 : idle_temperature[0]}
      M140 S{first_layer_bed_temperature[0]}
      G4 S30
      G28
      G1 Z50 F240
      G1 X2.0 Y10 F3000
      M104 S170
      M190 S{first_layer_bed_temperature[0]}
      G29
      M420 S1
      G1 Z10 F600
      G1 X2.0 Y10 F3000
      M104 S{first_layer_temperature[0]}
      M109 S{first_layer_temperature[0]}
      G92 E0
      G1 E-1 F1800
      G1 Z0.28 F240
      G1 E1 F1800
      G92 E0
      G1 X2.0 Y140 E10 F1500
      G1 X2.3 Y140 F5000
      G92 E0
      G1 X2.3 Y10 E10 F1200
      G92 E0
      G1 X6 Z2 F3000
    '';
    template_custom_gcode = "";
    thumbnails = "";
    thumbnails_format = "PNG";
    toolchange_gcode = "";
    travel_lift_before_obstacle = "0";
    travel_max_lift = "0";
    travel_ramping_lift = "0";
    travel_slope = "0";
    use_firmware_retraction = "0";
    use_relative_e_distances = "1";
    use_volumetric_e = "0";
    variable_layer_height = "0";
    wipe = "1";
    z_offset = "0";
  };

  "Ender-3" = {
    autoemit_temperature_commands = "0";
    bed_custom_model = "";
    bed_custom_texture = "";
    bed_shape = "0x0,220x0,220x220,0x220";
    before_layer_gcode = gcode ''
      ;BEFORE_LAYER_CHANGE
      G92 E0
      ;{layer_z}


    '';
    between_objects_gcode = "";
    binary_gcode = "0";
    color_change_gcode = "M600";
    cooling_tube_length = "5";
    cooling_tube_retraction = "91.5";
    custom_parameters_printer = "";
    default_filament_profile = ''"Generic PLA @CREALITY"'';
    default_print_profile = ''"0.16 mm OPTIMAL (0.4 mm nozzle) @CREALITY"'';
    deretract_speed = "30";
    end_gcode = gcode ''
      G1 E-3 F2400
      {if max_layer_z < max_print_height}G1 Z{z_offset+min(max_layer_z+5, max_print_height)} F600{endif}
      G1 X0 Y{print_bed_max[1]*0.9} F3000
      M140 S0
      M104 S0
      M107
      M84
    '';
    extra_loading_move = "-2";
    extruder_clearance_height = "25";
    extruder_clearance_radius = "55";
    extruder_colour = "#FCE94F";
    extruder_offset = "0x0";
    gcode_flavor = "marlin";
    high_current_on_filament_swap = "0";
    host_type = "prusalink";
    inherits = "";
    layer_gcode = gcode ''
      ;AFTER_LAYER_CHANGE
      ;{layer_z}
    '';
    machine_limits_usage = "emit_to_gcode";
    machine_max_acceleration_e = "5000";
    machine_max_acceleration_extruding = "500";
    machine_max_acceleration_retracting = "1000";
    machine_max_acceleration_travel = "1000";
    machine_max_acceleration_x = "500";
    machine_max_acceleration_y = "500";
    machine_max_acceleration_z = "100";
    machine_max_feedrate_e = "25";
    machine_max_feedrate_x = "500";
    machine_max_feedrate_y = "500";
    machine_max_feedrate_z = "5";
    machine_max_jerk_e = "5";
    machine_max_jerk_x = "10";
    machine_max_jerk_y = "10";
    machine_max_jerk_z = "0.4";
    machine_max_junction_deviation = "0,0";
    machine_min_extruding_rate = "0";
    machine_min_travel_rate = "0";
    max_layer_height = "0.32";
    max_print_height = "250";
    min_layer_height = "0.06";
    multimaterial_purging = "140";
    nozzle_diameter = "0.4";
    nozzle_high_flow = "0";
    parking_pos_retraction = "92";
    pause_print_gcode = "M25 ; pause print";
    prefer_clockwise_movements = "0";
    print_host = "";
    printer_model = "";
    printer_notes = "";
    printer_settings_id = ''"Ender-3 (makerspace, Bowden, no probe)"'';
    printer_technology = "FFF";
    printer_variant = "0.4";
    printer_vendor = "";
    printhost_apikey = "";
    printhost_cafile = "";
    remaining_times = "0";
    retract_before_travel = "1";
    retract_before_wipe = "0%";
    retract_layer_change = "1";
    retract_length = "5";
    retract_length_toolchange = "1";
    retract_lift = "0.2";
    retract_lift_above = "0.2";
    retract_lift_below = "0";
    retract_restart_extra = "0";
    retract_restart_extra_toolchange = "0";
    retract_speed = "40";
    silent_mode = "0";
    single_extruder_multi_material = "0";
    start_gcode = gcode ''
      G90
      M83
      M140 S{first_layer_bed_temperature[0]}
      M104 S150
      M190 S{first_layer_bed_temperature[0]}
      M109 S170
      G28
      G29
      M420 S1
      G1 Z10 F600
      G1 X2 Y10 F3000
      M104 S{first_layer_temperature[0]}
      M109 S{first_layer_temperature[0]}
      G92 E0
      G1 Z0.28 F600
      G1 X2 Y150 E12 F1500
      G1 X2.4 Y150 F5000
      G1 X2.4 Y20 E10 F1200
      G92 E0
      G1 Z2 F600
    '';
    template_custom_gcode = "";
    thumbnails = "";
    thumbnails_format = "PNG";
    toolchange_gcode = "";
    travel_lift_before_obstacle = "0";
    travel_max_lift = "0";
    travel_ramping_lift = "0";
    travel_slope = "0";
    use_firmware_retraction = "0";
    use_relative_e_distances = "1";
    use_volumetric_e = "0";
    variable_layer_height = "0";
    wipe = "1";
    z_offset = "0";
  };
}
