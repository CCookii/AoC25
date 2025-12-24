lines = [ line.split(": ") for line in open(0) ]

edges = {}
for line in lines:
    edges[line[0]] = line[1][:-1].split(" ")

def dfs(src, dst, excludes = ["out"], paths = 0):
    if src == dst:
        return paths + 1
    if src in excludes:
        return paths
    for node in edges[src]:
        paths = dfs(node, dst, excludes, paths)
    return paths

print( dfs("svr", "fft", "ysm eiz qmi qia coc out") * dfs("fft", "dac", "you qve iix out") * dfs("dac", "out") )
