#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "proc.h"

uint64 total_calls = -2;

uint64
sys_exit(void)
{
  int n;
  argint(0, &n);
  exit(n);
  return 0; // not reached
}

uint64
sys_getpid(void)
{
  return myproc()->pid;
}

uint64
sys_fork(void)
{
  return fork();
}

uint64
sys_wait(void)
{
  uint64 p;
  argaddr(0, &p);
  return wait(p);
}

uint64
sys_sbrk(void)
{
  uint64 addr;
  int n;

  argint(0, &n);
  addr = myproc()->sz;
  if (growproc(n) < 0)
    return -1;
  return addr;
}

uint64
sys_sleep(void)
{
  int n;
  uint ticks0;

  argint(0, &n);
  acquire(&tickslock);
  ticks0 = ticks;
  while (ticks - ticks0 < n)
  {
    if (killed(myproc()))
    {
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
  }
  release(&tickslock);
  return 0;
}

uint64
sys_kill(void)
{
  int pid;

  argint(0, &pid);
  return kill(pid);
}

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
  uint xticks;

  acquire(&tickslock);
  xticks = ticks;
  release(&tickslock);
  return xticks;
}

uint64
sys_waitx(void)
{
  uint64 addr, addr1, addr2;
  uint wtime, rtime;
  argaddr(0, &addr);
  argaddr(1, &addr1); // user virtual memory
  argaddr(2, &addr2);
  int ret = waitx(addr, &wtime, &rtime);
  struct proc *p = myproc();
  if (copyout(p->pagetable, addr1, (char *)&wtime, sizeof(int)) < 0)
    return -1;
  if (copyout(p->pagetable, addr2, (char *)&rtime, sizeof(int)) < 0)
    return -1;
  return ret;
}

uint64
sys_getsyscount(void)
{
  struct proc *p = myproc();

  char *syscall_names[] = {"fork", "exit", "wait", "pipe", "read", "kill", "exec", "fstat", "chdir", "dup", "getpid", "sbrk", "sleep", "uptime", "open", "write", "mknod", "unlink", "link", "mkdir", "close", "waitx", "getsyscount"};
  int mask;
  argint(0, &mask);
  int num_syscalls = -1;
  while (mask > 1)
  {
    num_syscalls++;
    mask >>= 1;
  }
  int count = 0;
  count += p->syscall_count[num_syscalls];

  printf("PID %d called %s %d times.\n", p->pid, syscall_names[num_syscalls], count);
  return count;
}

typedef void (*sig_handler_t)(void);

uint64
sys_sigalarm(void)
{
  int interval;
  // sig_handler_t handler; // obtained from the user program thru common interface using argint and argptr
  struct proc *p = myproc();

  argint(0, &interval);
  uint64 handler_addr;
  argaddr(1, &handler_addr);
  printf("%p\n", (void *)handler_addr);

  p->alarm_interval = interval;
  p->alarm_handler = (void*)handler_addr;
  p->check_if_in_alarm=1;
  return 0;
}

uint64
sys_sigreturn(void)
{
  struct proc *p = myproc();
  
  memmove(p->trapframe, p->alarm_tf, sizeof(struct trapframe)); // trapframe=current_trap_frame and alarm_tf->trapframe saved before alarm handler was called
  p->check_if_in_alarm = 0;                                      // Reset alarm state
  kfree(p->alarm_tf);
  return p->trapframe->a0;
}

uint64
sys_settickets(void)
{
  int n;
  argint(0,&n);
  if(n<1)
  {
    return -1;
  }
  struct proc*p=myproc();
  p->tickets=n;
  return 0;
}