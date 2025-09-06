# xv6

## Gotta count ‘em all
- adding pointer to syscall in kernel/syscall.h
- adding an array to store counts in proc.h
- adding function pointer to syscall.c
- implementing syscall in sysproc.c
    - make changes in alloc- to initialise array, exit-for storing child count also in parent recursively before exiting
- declaring function in defs.h and user.h
- creating own file as user\syscount.c 
- Adding system call to usys.S
- adding syscount.c in makefile

## Wake me up when my timer ends
- make changes in trap and sysproc
- use alarmtest
- adding pointer to sigalarm and sigreturn in kernel/syscall.h
- adding function pointer to syscall.c
- Adding alarmticks, alarmhandler, tickcount and other variable to struct proc in 'kernel/proc.h' and initialising them in 'kernel/proc.c'.
- Implementing the syscall in 'kernel/sysproc.c' and 'kernel/trap.c', this includes moving the memory from trapframe of the process to alarm trapframe when the tickcounts > alarmticks and then moving it back to trapframe of the process by calling sigreturn.
- Declaring these function in 'user/user.h'
- Adding the system calls to usys.S 

## Scheduler Overview

The `main.c` file calls the `scheduler()` function located in `kernel/proc.c`. This function is responsible for deciding which process runs next. It uses an assembly routine called `swtch` to save the current process's context and switch to the selected process.

## Lottery-Based Scheduling (LBS)

- A new system call called `settickets` allows processes to change their ticket counts.
- The LBS scheduler in `kernel/proc.c` chooses the next process to run based on a lottery system that considers the number of tickets each process has. If two processes have the same number of tickets, the one created first is given preference.
- After selecting a process, a context switch is performed to start executing it.
- When a child process is created with `fork` in `kernel/proc.c`, it inherits the ticket count from its parent. New processes without a parent start with 1 ticket.

## Multi-Level Feedback Queue (MLFQ) Implementation

- The MLFQ scheduler uses four queues (`q0` to `q3`), where `q0` has the highest priority and `q3` the lowest. 
- Three new functions were added: `enqueue_process`, `dequeue_process`, and `boost_priority`. During initialization, processes are added to the end of `q0` in the `alloproc` function.
- The scheduler checks the queues starting from the highest priority to find the first RUNNABLE process.
- When a process exits, it is removed from its current queue. In `kernel/trap.c`, if a process exceeds its time slice, it is moved to a lower priority queue. The scheduler also checks for RUNNABLE processes in higher priority queues to switch to.
- To prevent starvation, after every 48 ticks, all processes are moved back to `q0`.
- If a process gives up control of the CPU voluntarily, it is removed from its current queue and can be re-added to the same queue after waking up from an I/O operation.

## Comparison Between Schedulers

| Scheduler | Average Response Time | Average Waiting Time |
|-----------|-----------------------|----------------------|
| LBS       | 4                     | 110                  |
| RR        | 7                     | 106                  |
| MLFQ      | 8                     | 104                  |

The MLFQ algorithm achieved the lowest average waiting time, while the Round Robin (RR) algorithm provided the fastest average response time. Lottery-Based Scheduling (LBS) performed moderately, showing better performance in certain scenarios. The MLFQ algorithm achieved the lowest average waiting time by prioritizing processes based on their behavior, dynamically adjusting their priority to prevent starvation and ensure timely execution.


## Implications of Adding Arrival Time in Lottery-Based Scheduling

### Advantages
- **Probabilistic Fairness**: Processes with more tickets get more CPU time.
- **Flexibility**: Processes can increase their chances of execution by getting more tickets.

### Disadvantages
- **Performance Variability**: Randomness might lead to long waiting times for processes with fewer tickets.

### Key Considerations
1. Without arrival time, LBS might favor processes that are newer, allowing them to compete with older processes that have been waiting longer.
2. Ignoring arrival time increases the risk of starvation for processes that have fewer tickets, especially if new processes keep arriving.

### Potential Pitfalls
- If new processes receive a lot of tickets, older processes might be starved. Conversely, giving older processes too many tickets could delay new processes, affecting system responsiveness, particularly for interactive tasks.

If all processes have the same number of tickets, LBS becomes a random selection mechanism, where each process has an equal chance of being chosen to run.







