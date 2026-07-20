puts "======================================"
puts " Loading AES128 FINAL DATABASE"
puts "======================================"

restoreDesign \
/home/minh/Desktop/AES128/innovus/db/aes_top_final.enc \
aes_top

puts "======================================"
puts " AES128 FINAL DATABASE LOADED"
puts "======================================"

report_analysis_views
report_clocks
