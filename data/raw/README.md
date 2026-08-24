# Raw data

`Dartmouth6.mat` is the Dartmouth network from the Facebook100 dataset. The
MATLAB file contains an undirected adjacency matrix (`A`) and a seven-column
node-attribute matrix (`local_info`). The columns are status, gender, major,
second major, residence, class year, and high school; zero denotes missingness.

The analysis treats status code `1` as student, restricts the graph to those
users, and retains the largest connected component.

Data source:

Traud, A. L., Mucha, P. J., & Porter, M. A. (2012). Social structure of
Facebook networks. *Physica A*, 391(16), 4165-4180.
https://doi.org/10.1016/j.physa.2011.12.021

The data are redistributed for reproducibility and remain subject to the
original source's terms. This repository does not contain the contemporary
Dartmouth Instagram data discussed in the second half of the associated paper.

