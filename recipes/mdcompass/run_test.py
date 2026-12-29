"""Exercise compiled descriptor calculations and the graph backend."""
from importlib.metadata import version

import networkx as nx
import numpy as np

import compass
from compass.descriptors.correlations import compute_gc_matrix
from compass.descriptors.geometry import calc_min_dist
from compass.network.communities_cliques import CommunityDetector

# The version is read from the mdcompass distribution, not the compass module
assert compass.__version__ == version("mdcompass")

# Numba-compiled minimum distance between two sets of coordinates
assert calc_min_dist(np.zeros((1, 3)), np.array([[3.0, 4.0, 0.0], [10.0, 0.0, 0.0]])) == 5.0

# Generalized correlation: residue 1 follows residue 0, residues 2 and 3 are independent
rng = np.random.default_rng(0)
coords = rng.normal(size=(200, 4, 3))
coords[:, 1] = coords[:, 0] + 0.1 * rng.normal(size=(200, 3))
mi, gc = compute_gc_matrix(coords)
assert mi.shape == gc.shape == (4, 4)
assert np.isfinite(mi).all() and np.isfinite(gc).all()
np.testing.assert_allclose(gc, gc.T, atol=1e-6)
np.testing.assert_allclose(np.diag(gc), 1.0)
assert ((gc >= 0) & (gc <= 1)).all()
assert gc[0, 1] > 0.9 > gc[0, 2]

# Leiden through igraph: two disconnected cliques are two communities
graph = nx.disjoint_union(nx.complete_graph(4), nx.complete_graph(4))
communities, modularity = CommunityDetector(graph).detect_communities_leiden(seed=1)
assert set(communities) == set(range(8))
assert len(set(communities.values())) == 2
assert communities[0] == communities[3] != communities[4] == communities[7]
np.testing.assert_allclose(modularity, 0.5)
