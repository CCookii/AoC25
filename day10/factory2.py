import scipy as sp

boards = [ list(line.split(" ")) for line in open(0) ]

jolts = [ board[-1] for board in boards ]
buttons = [ board[1:-1] for board in boards ]

out=0
for i in range(len(boards)):
    rhs = list(map(int, jolts[i][1:-2].split(",")))
    mat = [ [0] * len(buttons[i]) for _ in range(len(rhs))]
    for j in range(len(buttons[i])):
        button = list(map(int, buttons[i][j][1:-1].split(",")))
        for b in button:
            mat[b][j] = 1
    c = [1] * len(buttons[i])
    res = sp.optimize.linprog(c, A_eq=mat, b_eq=rhs, integrality=c)
    out += res.fun
print(out)
