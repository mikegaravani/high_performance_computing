import matplotlib.pyplot as plt

#HARDCODED FROM JOB 5970 FOR SIMPLICITY - i know this is not the best practice
threads = [1, 2, 4, 8]
serial = [8.989271, 8.995202, 8.996524, 8.999369]
parallel = [8.993827, 4.501291, 2.252065, 1.128372]

speedup = [s / p for s, p in zip(serial, parallel)]

plt.plot(threads, speedup, 'o-', label='Measured speedup')
plt.plot(threads, threads, '--', label='Ideal speedup')

plt.xscale('log', base=2)
plt.xticks(threads, threads)
plt.xlabel('Number of threads')
plt.ylabel('Speedup')
plt.title('OpenMP Speedup (N = 10¹⁰)')
plt.legend()
plt.grid(True)

plt.savefig('speedup.png', dpi=300, bbox_inches='tight')
plt.show()