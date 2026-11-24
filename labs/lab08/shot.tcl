read_db [lindex [glob runs/wokwi/34-openroad-detailedplacement/*.odb] 0]
gui::set_display_controls "Heat Maps/Placement Density" visible true
gui::set_heatmap Placement ShowLegend 1
gui::fit
save_image -width 1600 $::out
