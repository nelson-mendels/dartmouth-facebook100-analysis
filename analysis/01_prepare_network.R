# Build the cleaned analytic network from Dartmouth6.mat.
#
# The paper restricts the raw graph to student users (status == 1) and then
# retains the student network's largest connected component.

source(file.path("R", "setup.R"))
require_file(DATA_PATH)

dartmouth <- clean_dartmouth_network(DATA_PATH)
cleaning_summary <- summarize_cleaning_steps(DATA_PATH)

saveRDS(
  dartmouth,
  file.path(PROCESSED_DIR, "dartmouth_clean_network.rds"),
  compress = "xz"
)
write_table(cleaning_summary, "cleaning_summary.csv")

message(
  "Prepared cleaned network: ",
  scales::comma(vcount(dartmouth$graph)), " nodes and ",
  scales::comma(ecount(dartmouth$graph)), " edges."
)

