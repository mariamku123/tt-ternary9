read_db [lindex [glob runs/wokwi/34-openroad-detailedplacement/*.odb] 0]
puts "==== check_placement (overlaps, off-site, off-row cells)"
check_placement -verbose
set block [ord::get_db_block]
set rows {}
foreach row [$block getRows] { lappend rows [list [lindex [[$row getBBox] ll] 1] [$row getBBox]] }
set dens {}
foreach r [lsort -integer -index 0 $rows] {
  set y [lindex $r 0]; set rb [lindex $r 1]; set used 0
  foreach inst [$block getInsts] {
    set m [$inst getMaster]; set n [$m getName]
    if {[string match "*fill*" $n] || [string match "*endcap*" $n]} continue
    set b [$inst getBBox]
    if {[$b yMin] == [$rb yMin]} { incr used [expr {[$b xMax] - [$b xMin]}] }
  }
  lappend dens [list [expr {100.0 * $used / ([$rb xMax] - [$rb xMin])}] [expr {$y / 1000.0}]]
}
puts "==== 5 most crowded rows (density % of row width, excl. fill/endcap; y in um)"
foreach d [lrange [lsort -real -decreasing -index 0 $dens] 0 4] { puts [format "  y=%6.1f  %5.1f%%" [lindex $d 1] [lindex $d 0]] }
puts [format "  emptiest row: %5.1f%%" [lindex [lsort -real -index 0 $dens] 0 0]]
