
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
    80000000:	0000b117          	auipc	sp,0xb
    80000004:	4c013103          	ld	sp,1216(sp) # 8000b4c0 <_GLOBAL_OFFSET_TABLE_+0x8>
    80000008:	6505                	lui	a0,0x1
    8000000a:	f14025f3          	csrr	a1,mhartid
    8000000e:	0585                	addi	a1,a1,1
    80000010:	02b50533          	mul	a0,a0,a1
    80000014:	912a                	add	sp,sp,a0
    80000016:	076000ef          	jal	8000008c <start>

000000008000001a <spin>:
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
// at timervec in kernelvec.S,
// which turns them into software interrupts for
// devintr() in trap.c.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e422                	sd	s0,8(sp)
    80000020:	0800                	addi	s0,sp,16
// which hart (core) is this?
static inline uint64
r_mhartid()
{
  uint64 x;
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    80000022:	f14027f3          	csrr	a5,mhartid
  // each CPU has a separate source of timer interrupts.
  int id = r_mhartid();
    80000026:	0007859b          	sext.w	a1,a5

  // ask the CLINT for a timer interrupt.
  int interval = 1000000; // cycles; about 1/10th second in qemu.
  *(uint64*)CLINT_MTIMECMP(id) = *(uint64*)CLINT_MTIME + interval;
    8000002a:	0037979b          	slliw	a5,a5,0x3
    8000002e:	02004737          	lui	a4,0x2004
    80000032:	97ba                	add	a5,a5,a4
    80000034:	0200c737          	lui	a4,0x200c
    80000038:	1761                	addi	a4,a4,-8 # 200bff8 <_entry-0x7dff4008>
    8000003a:	6318                	ld	a4,0(a4)
    8000003c:	000f4637          	lui	a2,0xf4
    80000040:	24060613          	addi	a2,a2,576 # f4240 <_entry-0x7ff0bdc0>
    80000044:	9732                	add	a4,a4,a2
    80000046:	e398                	sd	a4,0(a5)

  // prepare information in scratch[] for timervec.
  // scratch[0..2] : space for timervec to save registers.
  // scratch[3] : address of CLINT MTIMECMP register.
  // scratch[4] : desired interval (in cycles) between timer interrupts.
  uint64 *scratch = &timer_scratch[id][0];
    80000048:	00259693          	slli	a3,a1,0x2
    8000004c:	96ae                	add	a3,a3,a1
    8000004e:	068e                	slli	a3,a3,0x3
    80000050:	0000b717          	auipc	a4,0xb
    80000054:	4d070713          	addi	a4,a4,1232 # 8000b520 <timer_scratch>
    80000058:	9736                	add	a4,a4,a3
  scratch[3] = CLINT_MTIMECMP(id);
    8000005a:	ef1c                	sd	a5,24(a4)
  scratch[4] = interval;
    8000005c:	f310                	sd	a2,32(a4)
}

static inline void 
w_mscratch(uint64 x)
{
  asm volatile("csrw mscratch, %0" : : "r" (x));
    8000005e:	34071073          	csrw	mscratch,a4
  asm volatile("csrw mtvec, %0" : : "r" (x));
    80000062:	00006797          	auipc	a5,0x6
    80000066:	41e78793          	addi	a5,a5,1054 # 80006480 <timervec>
    8000006a:	30579073          	csrw	mtvec,a5
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    8000006e:	300027f3          	csrr	a5,mstatus

  // set the machine-mode trap handler.
  w_mtvec((uint64)timervec);

  // enable machine-mode interrupts.
  w_mstatus(r_mstatus() | MSTATUS_MIE);
    80000072:	0087e793          	ori	a5,a5,8
  asm volatile("csrw mstatus, %0" : : "r" (x));
    80000076:	30079073          	csrw	mstatus,a5
  asm volatile("csrr %0, mie" : "=r" (x) );
    8000007a:	304027f3          	csrr	a5,mie

  // enable machine-mode timer interrupts.
  w_mie(r_mie() | MIE_MTIE);
    8000007e:	0807e793          	ori	a5,a5,128
  asm volatile("csrw mie, %0" : : "r" (x));
    80000082:	30479073          	csrw	mie,a5
}
    80000086:	6422                	ld	s0,8(sp)
    80000088:	0141                	addi	sp,sp,16
    8000008a:	8082                	ret

000000008000008c <start>:
{
    8000008c:	1141                	addi	sp,sp,-16
    8000008e:	e406                	sd	ra,8(sp)
    80000090:	e022                	sd	s0,0(sp)
    80000092:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80000094:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    80000098:	7779                	lui	a4,0xffffe
    8000009a:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffd6c6f>
    8000009e:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    800000a0:	6705                	lui	a4,0x1
    800000a2:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    800000a6:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    800000a8:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    800000ac:	00001797          	auipc	a5,0x1
    800000b0:	e2678793          	addi	a5,a5,-474 # 80000ed2 <main>
    800000b4:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    800000b8:	4781                	li	a5,0
    800000ba:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    800000be:	67c1                	lui	a5,0x10
    800000c0:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    800000c2:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    800000c6:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    800000ca:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE | SIE_SSIE);
    800000ce:	2227e793          	ori	a5,a5,546
  asm volatile("csrw sie, %0" : : "r" (x));
    800000d2:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    800000d6:	57fd                	li	a5,-1
    800000d8:	83a9                	srli	a5,a5,0xa
    800000da:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    800000de:	47bd                	li	a5,15
    800000e0:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    800000e4:	00000097          	auipc	ra,0x0
    800000e8:	f38080e7          	jalr	-200(ra) # 8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000ec:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000f0:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000f2:	823e                	mv	tp,a5
  asm volatile("mret");
    800000f4:	30200073          	mret
}
    800000f8:	60a2                	ld	ra,8(sp)
    800000fa:	6402                	ld	s0,0(sp)
    800000fc:	0141                	addi	sp,sp,16
    800000fe:	8082                	ret

0000000080000100 <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    80000100:	715d                	addi	sp,sp,-80
    80000102:	e486                	sd	ra,72(sp)
    80000104:	e0a2                	sd	s0,64(sp)
    80000106:	f84a                	sd	s2,48(sp)
    80000108:	0880                	addi	s0,sp,80
  int i;

  for(i = 0; i < n; i++){
    8000010a:	04c05663          	blez	a2,80000156 <consolewrite+0x56>
    8000010e:	fc26                	sd	s1,56(sp)
    80000110:	f44e                	sd	s3,40(sp)
    80000112:	f052                	sd	s4,32(sp)
    80000114:	ec56                	sd	s5,24(sp)
    80000116:	8a2a                	mv	s4,a0
    80000118:	84ae                	mv	s1,a1
    8000011a:	89b2                	mv	s3,a2
    8000011c:	4901                	li	s2,0
    char c;
    if(either_copyin(&c, user_src, src+i, 1) == -1)
    8000011e:	5afd                	li	s5,-1
    80000120:	4685                	li	a3,1
    80000122:	8626                	mv	a2,s1
    80000124:	85d2                	mv	a1,s4
    80000126:	fbf40513          	addi	a0,s0,-65
    8000012a:	00002097          	auipc	ra,0x2
    8000012e:	66e080e7          	jalr	1646(ra) # 80002798 <either_copyin>
    80000132:	03550463          	beq	a0,s5,8000015a <consolewrite+0x5a>
      break;
    uartputc(c);
    80000136:	fbf44503          	lbu	a0,-65(s0)
    8000013a:	00000097          	auipc	ra,0x0
    8000013e:	7e4080e7          	jalr	2020(ra) # 8000091e <uartputc>
  for(i = 0; i < n; i++){
    80000142:	2905                	addiw	s2,s2,1
    80000144:	0485                	addi	s1,s1,1
    80000146:	fd299de3          	bne	s3,s2,80000120 <consolewrite+0x20>
    8000014a:	894e                	mv	s2,s3
    8000014c:	74e2                	ld	s1,56(sp)
    8000014e:	79a2                	ld	s3,40(sp)
    80000150:	7a02                	ld	s4,32(sp)
    80000152:	6ae2                	ld	s5,24(sp)
    80000154:	a039                	j	80000162 <consolewrite+0x62>
    80000156:	4901                	li	s2,0
    80000158:	a029                	j	80000162 <consolewrite+0x62>
    8000015a:	74e2                	ld	s1,56(sp)
    8000015c:	79a2                	ld	s3,40(sp)
    8000015e:	7a02                	ld	s4,32(sp)
    80000160:	6ae2                	ld	s5,24(sp)
  }

  return i;
}
    80000162:	854a                	mv	a0,s2
    80000164:	60a6                	ld	ra,72(sp)
    80000166:	6406                	ld	s0,64(sp)
    80000168:	7942                	ld	s2,48(sp)
    8000016a:	6161                	addi	sp,sp,80
    8000016c:	8082                	ret

000000008000016e <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    8000016e:	711d                	addi	sp,sp,-96
    80000170:	ec86                	sd	ra,88(sp)
    80000172:	e8a2                	sd	s0,80(sp)
    80000174:	e4a6                	sd	s1,72(sp)
    80000176:	e0ca                	sd	s2,64(sp)
    80000178:	fc4e                	sd	s3,56(sp)
    8000017a:	f852                	sd	s4,48(sp)
    8000017c:	f456                	sd	s5,40(sp)
    8000017e:	f05a                	sd	s6,32(sp)
    80000180:	1080                	addi	s0,sp,96
    80000182:	8aaa                	mv	s5,a0
    80000184:	8a2e                	mv	s4,a1
    80000186:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000188:	00060b1b          	sext.w	s6,a2
  acquire(&cons.lock);
    8000018c:	00013517          	auipc	a0,0x13
    80000190:	4d450513          	addi	a0,a0,1236 # 80013660 <cons>
    80000194:	00001097          	auipc	ra,0x1
    80000198:	aa4080e7          	jalr	-1372(ra) # 80000c38 <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    8000019c:	00013497          	auipc	s1,0x13
    800001a0:	4c448493          	addi	s1,s1,1220 # 80013660 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800001a4:	00013917          	auipc	s2,0x13
    800001a8:	55490913          	addi	s2,s2,1364 # 800136f8 <cons+0x98>
  while(n > 0){
    800001ac:	0d305763          	blez	s3,8000027a <consoleread+0x10c>
    while(cons.r == cons.w){
    800001b0:	0984a783          	lw	a5,152(s1)
    800001b4:	09c4a703          	lw	a4,156(s1)
    800001b8:	0af71c63          	bne	a4,a5,80000270 <consoleread+0x102>
      if(killed(myproc())){
    800001bc:	00002097          	auipc	ra,0x2
    800001c0:	8ba080e7          	jalr	-1862(ra) # 80001a76 <myproc>
    800001c4:	00002097          	auipc	ra,0x2
    800001c8:	41e080e7          	jalr	1054(ra) # 800025e2 <killed>
    800001cc:	e52d                	bnez	a0,80000236 <consoleread+0xc8>
      sleep(&cons.r, &cons.lock);
    800001ce:	85a6                	mv	a1,s1
    800001d0:	854a                	mv	a0,s2
    800001d2:	00002097          	auipc	ra,0x2
    800001d6:	122080e7          	jalr	290(ra) # 800022f4 <sleep>
    while(cons.r == cons.w){
    800001da:	0984a783          	lw	a5,152(s1)
    800001de:	09c4a703          	lw	a4,156(s1)
    800001e2:	fcf70de3          	beq	a4,a5,800001bc <consoleread+0x4e>
    800001e6:	ec5e                	sd	s7,24(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001e8:	00013717          	auipc	a4,0x13
    800001ec:	47870713          	addi	a4,a4,1144 # 80013660 <cons>
    800001f0:	0017869b          	addiw	a3,a5,1
    800001f4:	08d72c23          	sw	a3,152(a4)
    800001f8:	07f7f693          	andi	a3,a5,127
    800001fc:	9736                	add	a4,a4,a3
    800001fe:	01874703          	lbu	a4,24(a4)
    80000202:	00070b9b          	sext.w	s7,a4

    if(c == C('D')){  // end-of-file
    80000206:	4691                	li	a3,4
    80000208:	04db8a63          	beq	s7,a3,8000025c <consoleread+0xee>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    8000020c:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000210:	4685                	li	a3,1
    80000212:	faf40613          	addi	a2,s0,-81
    80000216:	85d2                	mv	a1,s4
    80000218:	8556                	mv	a0,s5
    8000021a:	00002097          	auipc	ra,0x2
    8000021e:	528080e7          	jalr	1320(ra) # 80002742 <either_copyout>
    80000222:	57fd                	li	a5,-1
    80000224:	04f50a63          	beq	a0,a5,80000278 <consoleread+0x10a>
      break;

    dst++;
    80000228:	0a05                	addi	s4,s4,1
    --n;
    8000022a:	39fd                	addiw	s3,s3,-1

    if(c == '\n'){
    8000022c:	47a9                	li	a5,10
    8000022e:	06fb8163          	beq	s7,a5,80000290 <consoleread+0x122>
    80000232:	6be2                	ld	s7,24(sp)
    80000234:	bfa5                	j	800001ac <consoleread+0x3e>
        release(&cons.lock);
    80000236:	00013517          	auipc	a0,0x13
    8000023a:	42a50513          	addi	a0,a0,1066 # 80013660 <cons>
    8000023e:	00001097          	auipc	ra,0x1
    80000242:	aae080e7          	jalr	-1362(ra) # 80000cec <release>
        return -1;
    80000246:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80000248:	60e6                	ld	ra,88(sp)
    8000024a:	6446                	ld	s0,80(sp)
    8000024c:	64a6                	ld	s1,72(sp)
    8000024e:	6906                	ld	s2,64(sp)
    80000250:	79e2                	ld	s3,56(sp)
    80000252:	7a42                	ld	s4,48(sp)
    80000254:	7aa2                	ld	s5,40(sp)
    80000256:	7b02                	ld	s6,32(sp)
    80000258:	6125                	addi	sp,sp,96
    8000025a:	8082                	ret
      if(n < target){
    8000025c:	0009871b          	sext.w	a4,s3
    80000260:	01677a63          	bgeu	a4,s6,80000274 <consoleread+0x106>
        cons.r--;
    80000264:	00013717          	auipc	a4,0x13
    80000268:	48f72a23          	sw	a5,1172(a4) # 800136f8 <cons+0x98>
    8000026c:	6be2                	ld	s7,24(sp)
    8000026e:	a031                	j	8000027a <consoleread+0x10c>
    80000270:	ec5e                	sd	s7,24(sp)
    80000272:	bf9d                	j	800001e8 <consoleread+0x7a>
    80000274:	6be2                	ld	s7,24(sp)
    80000276:	a011                	j	8000027a <consoleread+0x10c>
    80000278:	6be2                	ld	s7,24(sp)
  release(&cons.lock);
    8000027a:	00013517          	auipc	a0,0x13
    8000027e:	3e650513          	addi	a0,a0,998 # 80013660 <cons>
    80000282:	00001097          	auipc	ra,0x1
    80000286:	a6a080e7          	jalr	-1430(ra) # 80000cec <release>
  return target - n;
    8000028a:	413b053b          	subw	a0,s6,s3
    8000028e:	bf6d                	j	80000248 <consoleread+0xda>
    80000290:	6be2                	ld	s7,24(sp)
    80000292:	b7e5                	j	8000027a <consoleread+0x10c>

0000000080000294 <consputc>:
{
    80000294:	1141                	addi	sp,sp,-16
    80000296:	e406                	sd	ra,8(sp)
    80000298:	e022                	sd	s0,0(sp)
    8000029a:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    8000029c:	10000793          	li	a5,256
    800002a0:	00f50a63          	beq	a0,a5,800002b4 <consputc+0x20>
    uartputc_sync(c);
    800002a4:	00000097          	auipc	ra,0x0
    800002a8:	59c080e7          	jalr	1436(ra) # 80000840 <uartputc_sync>
}
    800002ac:	60a2                	ld	ra,8(sp)
    800002ae:	6402                	ld	s0,0(sp)
    800002b0:	0141                	addi	sp,sp,16
    800002b2:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    800002b4:	4521                	li	a0,8
    800002b6:	00000097          	auipc	ra,0x0
    800002ba:	58a080e7          	jalr	1418(ra) # 80000840 <uartputc_sync>
    800002be:	02000513          	li	a0,32
    800002c2:	00000097          	auipc	ra,0x0
    800002c6:	57e080e7          	jalr	1406(ra) # 80000840 <uartputc_sync>
    800002ca:	4521                	li	a0,8
    800002cc:	00000097          	auipc	ra,0x0
    800002d0:	574080e7          	jalr	1396(ra) # 80000840 <uartputc_sync>
    800002d4:	bfe1                	j	800002ac <consputc+0x18>

00000000800002d6 <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002d6:	1101                	addi	sp,sp,-32
    800002d8:	ec06                	sd	ra,24(sp)
    800002da:	e822                	sd	s0,16(sp)
    800002dc:	e426                	sd	s1,8(sp)
    800002de:	1000                	addi	s0,sp,32
    800002e0:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002e2:	00013517          	auipc	a0,0x13
    800002e6:	37e50513          	addi	a0,a0,894 # 80013660 <cons>
    800002ea:	00001097          	auipc	ra,0x1
    800002ee:	94e080e7          	jalr	-1714(ra) # 80000c38 <acquire>

  switch(c){
    800002f2:	47d5                	li	a5,21
    800002f4:	0af48563          	beq	s1,a5,8000039e <consoleintr+0xc8>
    800002f8:	0297c963          	blt	a5,s1,8000032a <consoleintr+0x54>
    800002fc:	47a1                	li	a5,8
    800002fe:	0ef48c63          	beq	s1,a5,800003f6 <consoleintr+0x120>
    80000302:	47c1                	li	a5,16
    80000304:	10f49f63          	bne	s1,a5,80000422 <consoleintr+0x14c>
  case C('P'):  // Print process list.
    procdump();
    80000308:	00002097          	auipc	ra,0x2
    8000030c:	4e6080e7          	jalr	1254(ra) # 800027ee <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    80000310:	00013517          	auipc	a0,0x13
    80000314:	35050513          	addi	a0,a0,848 # 80013660 <cons>
    80000318:	00001097          	auipc	ra,0x1
    8000031c:	9d4080e7          	jalr	-1580(ra) # 80000cec <release>
}
    80000320:	60e2                	ld	ra,24(sp)
    80000322:	6442                	ld	s0,16(sp)
    80000324:	64a2                	ld	s1,8(sp)
    80000326:	6105                	addi	sp,sp,32
    80000328:	8082                	ret
  switch(c){
    8000032a:	07f00793          	li	a5,127
    8000032e:	0cf48463          	beq	s1,a5,800003f6 <consoleintr+0x120>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    80000332:	00013717          	auipc	a4,0x13
    80000336:	32e70713          	addi	a4,a4,814 # 80013660 <cons>
    8000033a:	0a072783          	lw	a5,160(a4)
    8000033e:	09872703          	lw	a4,152(a4)
    80000342:	9f99                	subw	a5,a5,a4
    80000344:	07f00713          	li	a4,127
    80000348:	fcf764e3          	bltu	a4,a5,80000310 <consoleintr+0x3a>
      c = (c == '\r') ? '\n' : c;
    8000034c:	47b5                	li	a5,13
    8000034e:	0cf48d63          	beq	s1,a5,80000428 <consoleintr+0x152>
      consputc(c);
    80000352:	8526                	mv	a0,s1
    80000354:	00000097          	auipc	ra,0x0
    80000358:	f40080e7          	jalr	-192(ra) # 80000294 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    8000035c:	00013797          	auipc	a5,0x13
    80000360:	30478793          	addi	a5,a5,772 # 80013660 <cons>
    80000364:	0a07a683          	lw	a3,160(a5)
    80000368:	0016871b          	addiw	a4,a3,1
    8000036c:	0007061b          	sext.w	a2,a4
    80000370:	0ae7a023          	sw	a4,160(a5)
    80000374:	07f6f693          	andi	a3,a3,127
    80000378:	97b6                	add	a5,a5,a3
    8000037a:	00978c23          	sb	s1,24(a5)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    8000037e:	47a9                	li	a5,10
    80000380:	0cf48b63          	beq	s1,a5,80000456 <consoleintr+0x180>
    80000384:	4791                	li	a5,4
    80000386:	0cf48863          	beq	s1,a5,80000456 <consoleintr+0x180>
    8000038a:	00013797          	auipc	a5,0x13
    8000038e:	36e7a783          	lw	a5,878(a5) # 800136f8 <cons+0x98>
    80000392:	9f1d                	subw	a4,a4,a5
    80000394:	08000793          	li	a5,128
    80000398:	f6f71ce3          	bne	a4,a5,80000310 <consoleintr+0x3a>
    8000039c:	a86d                	j	80000456 <consoleintr+0x180>
    8000039e:	e04a                	sd	s2,0(sp)
    while(cons.e != cons.w &&
    800003a0:	00013717          	auipc	a4,0x13
    800003a4:	2c070713          	addi	a4,a4,704 # 80013660 <cons>
    800003a8:	0a072783          	lw	a5,160(a4)
    800003ac:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    800003b0:	00013497          	auipc	s1,0x13
    800003b4:	2b048493          	addi	s1,s1,688 # 80013660 <cons>
    while(cons.e != cons.w &&
    800003b8:	4929                	li	s2,10
    800003ba:	02f70a63          	beq	a4,a5,800003ee <consoleintr+0x118>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    800003be:	37fd                	addiw	a5,a5,-1
    800003c0:	07f7f713          	andi	a4,a5,127
    800003c4:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    800003c6:	01874703          	lbu	a4,24(a4)
    800003ca:	03270463          	beq	a4,s2,800003f2 <consoleintr+0x11c>
      cons.e--;
    800003ce:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    800003d2:	10000513          	li	a0,256
    800003d6:	00000097          	auipc	ra,0x0
    800003da:	ebe080e7          	jalr	-322(ra) # 80000294 <consputc>
    while(cons.e != cons.w &&
    800003de:	0a04a783          	lw	a5,160(s1)
    800003e2:	09c4a703          	lw	a4,156(s1)
    800003e6:	fcf71ce3          	bne	a4,a5,800003be <consoleintr+0xe8>
    800003ea:	6902                	ld	s2,0(sp)
    800003ec:	b715                	j	80000310 <consoleintr+0x3a>
    800003ee:	6902                	ld	s2,0(sp)
    800003f0:	b705                	j	80000310 <consoleintr+0x3a>
    800003f2:	6902                	ld	s2,0(sp)
    800003f4:	bf31                	j	80000310 <consoleintr+0x3a>
    if(cons.e != cons.w){
    800003f6:	00013717          	auipc	a4,0x13
    800003fa:	26a70713          	addi	a4,a4,618 # 80013660 <cons>
    800003fe:	0a072783          	lw	a5,160(a4)
    80000402:	09c72703          	lw	a4,156(a4)
    80000406:	f0f705e3          	beq	a4,a5,80000310 <consoleintr+0x3a>
      cons.e--;
    8000040a:	37fd                	addiw	a5,a5,-1
    8000040c:	00013717          	auipc	a4,0x13
    80000410:	2ef72a23          	sw	a5,756(a4) # 80013700 <cons+0xa0>
      consputc(BACKSPACE);
    80000414:	10000513          	li	a0,256
    80000418:	00000097          	auipc	ra,0x0
    8000041c:	e7c080e7          	jalr	-388(ra) # 80000294 <consputc>
    80000420:	bdc5                	j	80000310 <consoleintr+0x3a>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    80000422:	ee0487e3          	beqz	s1,80000310 <consoleintr+0x3a>
    80000426:	b731                	j	80000332 <consoleintr+0x5c>
      consputc(c);
    80000428:	4529                	li	a0,10
    8000042a:	00000097          	auipc	ra,0x0
    8000042e:	e6a080e7          	jalr	-406(ra) # 80000294 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000432:	00013797          	auipc	a5,0x13
    80000436:	22e78793          	addi	a5,a5,558 # 80013660 <cons>
    8000043a:	0a07a703          	lw	a4,160(a5)
    8000043e:	0017069b          	addiw	a3,a4,1
    80000442:	0006861b          	sext.w	a2,a3
    80000446:	0ad7a023          	sw	a3,160(a5)
    8000044a:	07f77713          	andi	a4,a4,127
    8000044e:	97ba                	add	a5,a5,a4
    80000450:	4729                	li	a4,10
    80000452:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    80000456:	00013797          	auipc	a5,0x13
    8000045a:	2ac7a323          	sw	a2,678(a5) # 800136fc <cons+0x9c>
        wakeup(&cons.r);
    8000045e:	00013517          	auipc	a0,0x13
    80000462:	29a50513          	addi	a0,a0,666 # 800136f8 <cons+0x98>
    80000466:	00002097          	auipc	ra,0x2
    8000046a:	ef2080e7          	jalr	-270(ra) # 80002358 <wakeup>
    8000046e:	b54d                	j	80000310 <consoleintr+0x3a>

0000000080000470 <consoleinit>:

void
consoleinit(void)
{
    80000470:	1141                	addi	sp,sp,-16
    80000472:	e406                	sd	ra,8(sp)
    80000474:	e022                	sd	s0,0(sp)
    80000476:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    80000478:	00008597          	auipc	a1,0x8
    8000047c:	b8858593          	addi	a1,a1,-1144 # 80008000 <etext>
    80000480:	00013517          	auipc	a0,0x13
    80000484:	1e050513          	addi	a0,a0,480 # 80013660 <cons>
    80000488:	00000097          	auipc	ra,0x0
    8000048c:	720080e7          	jalr	1824(ra) # 80000ba8 <initlock>

  uartinit();
    80000490:	00000097          	auipc	ra,0x0
    80000494:	354080e7          	jalr	852(ra) # 800007e4 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000498:	00026797          	auipc	a5,0x26
    8000049c:	56078793          	addi	a5,a5,1376 # 800269f8 <devsw>
    800004a0:	00000717          	auipc	a4,0x0
    800004a4:	cce70713          	addi	a4,a4,-818 # 8000016e <consoleread>
    800004a8:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    800004aa:	00000717          	auipc	a4,0x0
    800004ae:	c5670713          	addi	a4,a4,-938 # 80000100 <consolewrite>
    800004b2:	ef98                	sd	a4,24(a5)
}
    800004b4:	60a2                	ld	ra,8(sp)
    800004b6:	6402                	ld	s0,0(sp)
    800004b8:	0141                	addi	sp,sp,16
    800004ba:	8082                	ret

00000000800004bc <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(int xx, int base, int sign)
{
    800004bc:	7179                	addi	sp,sp,-48
    800004be:	f406                	sd	ra,40(sp)
    800004c0:	f022                	sd	s0,32(sp)
    800004c2:	1800                	addi	s0,sp,48
  char buf[16];
  int i;
  uint x;

  if(sign && (sign = xx < 0))
    800004c4:	c219                	beqz	a2,800004ca <printint+0xe>
    800004c6:	08054963          	bltz	a0,80000558 <printint+0x9c>
    x = -xx;
  else
    x = xx;
    800004ca:	2501                	sext.w	a0,a0
    800004cc:	4881                	li	a7,0
    800004ce:	fd040693          	addi	a3,s0,-48

  i = 0;
    800004d2:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    800004d4:	2581                	sext.w	a1,a1
    800004d6:	00008617          	auipc	a2,0x8
    800004da:	35a60613          	addi	a2,a2,858 # 80008830 <digits>
    800004de:	883a                	mv	a6,a4
    800004e0:	2705                	addiw	a4,a4,1
    800004e2:	02b577bb          	remuw	a5,a0,a1
    800004e6:	1782                	slli	a5,a5,0x20
    800004e8:	9381                	srli	a5,a5,0x20
    800004ea:	97b2                	add	a5,a5,a2
    800004ec:	0007c783          	lbu	a5,0(a5)
    800004f0:	00f68023          	sb	a5,0(a3)
  } while((x /= base) != 0);
    800004f4:	0005079b          	sext.w	a5,a0
    800004f8:	02b5553b          	divuw	a0,a0,a1
    800004fc:	0685                	addi	a3,a3,1
    800004fe:	feb7f0e3          	bgeu	a5,a1,800004de <printint+0x22>

  if(sign)
    80000502:	00088c63          	beqz	a7,8000051a <printint+0x5e>
    buf[i++] = '-';
    80000506:	fe070793          	addi	a5,a4,-32
    8000050a:	00878733          	add	a4,a5,s0
    8000050e:	02d00793          	li	a5,45
    80000512:	fef70823          	sb	a5,-16(a4)
    80000516:	0028071b          	addiw	a4,a6,2

  while(--i >= 0)
    8000051a:	02e05b63          	blez	a4,80000550 <printint+0x94>
    8000051e:	ec26                	sd	s1,24(sp)
    80000520:	e84a                	sd	s2,16(sp)
    80000522:	fd040793          	addi	a5,s0,-48
    80000526:	00e784b3          	add	s1,a5,a4
    8000052a:	fff78913          	addi	s2,a5,-1
    8000052e:	993a                	add	s2,s2,a4
    80000530:	377d                	addiw	a4,a4,-1
    80000532:	1702                	slli	a4,a4,0x20
    80000534:	9301                	srli	a4,a4,0x20
    80000536:	40e90933          	sub	s2,s2,a4
    consputc(buf[i]);
    8000053a:	fff4c503          	lbu	a0,-1(s1)
    8000053e:	00000097          	auipc	ra,0x0
    80000542:	d56080e7          	jalr	-682(ra) # 80000294 <consputc>
  while(--i >= 0)
    80000546:	14fd                	addi	s1,s1,-1
    80000548:	ff2499e3          	bne	s1,s2,8000053a <printint+0x7e>
    8000054c:	64e2                	ld	s1,24(sp)
    8000054e:	6942                	ld	s2,16(sp)
}
    80000550:	70a2                	ld	ra,40(sp)
    80000552:	7402                	ld	s0,32(sp)
    80000554:	6145                	addi	sp,sp,48
    80000556:	8082                	ret
    x = -xx;
    80000558:	40a0053b          	negw	a0,a0
  if(sign && (sign = xx < 0))
    8000055c:	4885                	li	a7,1
    x = -xx;
    8000055e:	bf85                	j	800004ce <printint+0x12>

0000000080000560 <panic>:
    release(&pr.lock);
}

void
panic(char *s)
{
    80000560:	1101                	addi	sp,sp,-32
    80000562:	ec06                	sd	ra,24(sp)
    80000564:	e822                	sd	s0,16(sp)
    80000566:	e426                	sd	s1,8(sp)
    80000568:	1000                	addi	s0,sp,32
    8000056a:	84aa                	mv	s1,a0
  pr.locking = 0;
    8000056c:	00013797          	auipc	a5,0x13
    80000570:	1a07aa23          	sw	zero,436(a5) # 80013720 <pr+0x18>
  printf("panic: ");
    80000574:	00008517          	auipc	a0,0x8
    80000578:	a9450513          	addi	a0,a0,-1388 # 80008008 <etext+0x8>
    8000057c:	00000097          	auipc	ra,0x0
    80000580:	02e080e7          	jalr	46(ra) # 800005aa <printf>
  printf(s);
    80000584:	8526                	mv	a0,s1
    80000586:	00000097          	auipc	ra,0x0
    8000058a:	024080e7          	jalr	36(ra) # 800005aa <printf>
  printf("\n");
    8000058e:	00008517          	auipc	a0,0x8
    80000592:	a8250513          	addi	a0,a0,-1406 # 80008010 <etext+0x10>
    80000596:	00000097          	auipc	ra,0x0
    8000059a:	014080e7          	jalr	20(ra) # 800005aa <printf>
  panicked = 1; // freeze uart output from other CPUs
    8000059e:	4785                	li	a5,1
    800005a0:	0000b717          	auipc	a4,0xb
    800005a4:	f4f72023          	sw	a5,-192(a4) # 8000b4e0 <panicked>
  for(;;)
    800005a8:	a001                	j	800005a8 <panic+0x48>

00000000800005aa <printf>:
{
    800005aa:	7131                	addi	sp,sp,-192
    800005ac:	fc86                	sd	ra,120(sp)
    800005ae:	f8a2                	sd	s0,112(sp)
    800005b0:	e8d2                	sd	s4,80(sp)
    800005b2:	f06a                	sd	s10,32(sp)
    800005b4:	0100                	addi	s0,sp,128
    800005b6:	8a2a                	mv	s4,a0
    800005b8:	e40c                	sd	a1,8(s0)
    800005ba:	e810                	sd	a2,16(s0)
    800005bc:	ec14                	sd	a3,24(s0)
    800005be:	f018                	sd	a4,32(s0)
    800005c0:	f41c                	sd	a5,40(s0)
    800005c2:	03043823          	sd	a6,48(s0)
    800005c6:	03143c23          	sd	a7,56(s0)
  locking = pr.locking;
    800005ca:	00013d17          	auipc	s10,0x13
    800005ce:	156d2d03          	lw	s10,342(s10) # 80013720 <pr+0x18>
  if(locking)
    800005d2:	040d1463          	bnez	s10,8000061a <printf+0x70>
  if (fmt == 0)
    800005d6:	040a0b63          	beqz	s4,8000062c <printf+0x82>
  va_start(ap, fmt);
    800005da:	00840793          	addi	a5,s0,8
    800005de:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
    800005e2:	000a4503          	lbu	a0,0(s4)
    800005e6:	18050b63          	beqz	a0,8000077c <printf+0x1d2>
    800005ea:	f4a6                	sd	s1,104(sp)
    800005ec:	f0ca                	sd	s2,96(sp)
    800005ee:	ecce                	sd	s3,88(sp)
    800005f0:	e4d6                	sd	s5,72(sp)
    800005f2:	e0da                	sd	s6,64(sp)
    800005f4:	fc5e                	sd	s7,56(sp)
    800005f6:	f862                	sd	s8,48(sp)
    800005f8:	f466                	sd	s9,40(sp)
    800005fa:	ec6e                	sd	s11,24(sp)
    800005fc:	4981                	li	s3,0
    if(c != '%'){
    800005fe:	02500b13          	li	s6,37
    switch(c){
    80000602:	07000b93          	li	s7,112
  consputc('x');
    80000606:	4cc1                	li	s9,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    80000608:	00008a97          	auipc	s5,0x8
    8000060c:	228a8a93          	addi	s5,s5,552 # 80008830 <digits>
    switch(c){
    80000610:	07300c13          	li	s8,115
    80000614:	06400d93          	li	s11,100
    80000618:	a0b1                	j	80000664 <printf+0xba>
    acquire(&pr.lock);
    8000061a:	00013517          	auipc	a0,0x13
    8000061e:	0ee50513          	addi	a0,a0,238 # 80013708 <pr>
    80000622:	00000097          	auipc	ra,0x0
    80000626:	616080e7          	jalr	1558(ra) # 80000c38 <acquire>
    8000062a:	b775                	j	800005d6 <printf+0x2c>
    8000062c:	f4a6                	sd	s1,104(sp)
    8000062e:	f0ca                	sd	s2,96(sp)
    80000630:	ecce                	sd	s3,88(sp)
    80000632:	e4d6                	sd	s5,72(sp)
    80000634:	e0da                	sd	s6,64(sp)
    80000636:	fc5e                	sd	s7,56(sp)
    80000638:	f862                	sd	s8,48(sp)
    8000063a:	f466                	sd	s9,40(sp)
    8000063c:	ec6e                	sd	s11,24(sp)
    panic("null fmt");
    8000063e:	00008517          	auipc	a0,0x8
    80000642:	9e250513          	addi	a0,a0,-1566 # 80008020 <etext+0x20>
    80000646:	00000097          	auipc	ra,0x0
    8000064a:	f1a080e7          	jalr	-230(ra) # 80000560 <panic>
      consputc(c);
    8000064e:	00000097          	auipc	ra,0x0
    80000652:	c46080e7          	jalr	-954(ra) # 80000294 <consputc>
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
    80000656:	2985                	addiw	s3,s3,1
    80000658:	013a07b3          	add	a5,s4,s3
    8000065c:	0007c503          	lbu	a0,0(a5)
    80000660:	10050563          	beqz	a0,8000076a <printf+0x1c0>
    if(c != '%'){
    80000664:	ff6515e3          	bne	a0,s6,8000064e <printf+0xa4>
    c = fmt[++i] & 0xff;
    80000668:	2985                	addiw	s3,s3,1
    8000066a:	013a07b3          	add	a5,s4,s3
    8000066e:	0007c783          	lbu	a5,0(a5)
    80000672:	0007849b          	sext.w	s1,a5
    if(c == 0)
    80000676:	10078b63          	beqz	a5,8000078c <printf+0x1e2>
    switch(c){
    8000067a:	05778a63          	beq	a5,s7,800006ce <printf+0x124>
    8000067e:	02fbf663          	bgeu	s7,a5,800006aa <printf+0x100>
    80000682:	09878863          	beq	a5,s8,80000712 <printf+0x168>
    80000686:	07800713          	li	a4,120
    8000068a:	0ce79563          	bne	a5,a4,80000754 <printf+0x1aa>
      printint(va_arg(ap, int), 16, 1);
    8000068e:	f8843783          	ld	a5,-120(s0)
    80000692:	00878713          	addi	a4,a5,8
    80000696:	f8e43423          	sd	a4,-120(s0)
    8000069a:	4605                	li	a2,1
    8000069c:	85e6                	mv	a1,s9
    8000069e:	4388                	lw	a0,0(a5)
    800006a0:	00000097          	auipc	ra,0x0
    800006a4:	e1c080e7          	jalr	-484(ra) # 800004bc <printint>
      break;
    800006a8:	b77d                	j	80000656 <printf+0xac>
    switch(c){
    800006aa:	09678f63          	beq	a5,s6,80000748 <printf+0x19e>
    800006ae:	0bb79363          	bne	a5,s11,80000754 <printf+0x1aa>
      printint(va_arg(ap, int), 10, 1);
    800006b2:	f8843783          	ld	a5,-120(s0)
    800006b6:	00878713          	addi	a4,a5,8
    800006ba:	f8e43423          	sd	a4,-120(s0)
    800006be:	4605                	li	a2,1
    800006c0:	45a9                	li	a1,10
    800006c2:	4388                	lw	a0,0(a5)
    800006c4:	00000097          	auipc	ra,0x0
    800006c8:	df8080e7          	jalr	-520(ra) # 800004bc <printint>
      break;
    800006cc:	b769                	j	80000656 <printf+0xac>
      printptr(va_arg(ap, uint64));
    800006ce:	f8843783          	ld	a5,-120(s0)
    800006d2:	00878713          	addi	a4,a5,8
    800006d6:	f8e43423          	sd	a4,-120(s0)
    800006da:	0007b903          	ld	s2,0(a5)
  consputc('0');
    800006de:	03000513          	li	a0,48
    800006e2:	00000097          	auipc	ra,0x0
    800006e6:	bb2080e7          	jalr	-1102(ra) # 80000294 <consputc>
  consputc('x');
    800006ea:	07800513          	li	a0,120
    800006ee:	00000097          	auipc	ra,0x0
    800006f2:	ba6080e7          	jalr	-1114(ra) # 80000294 <consputc>
    800006f6:	84e6                	mv	s1,s9
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800006f8:	03c95793          	srli	a5,s2,0x3c
    800006fc:	97d6                	add	a5,a5,s5
    800006fe:	0007c503          	lbu	a0,0(a5)
    80000702:	00000097          	auipc	ra,0x0
    80000706:	b92080e7          	jalr	-1134(ra) # 80000294 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    8000070a:	0912                	slli	s2,s2,0x4
    8000070c:	34fd                	addiw	s1,s1,-1
    8000070e:	f4ed                	bnez	s1,800006f8 <printf+0x14e>
    80000710:	b799                	j	80000656 <printf+0xac>
      if((s = va_arg(ap, char*)) == 0)
    80000712:	f8843783          	ld	a5,-120(s0)
    80000716:	00878713          	addi	a4,a5,8
    8000071a:	f8e43423          	sd	a4,-120(s0)
    8000071e:	6384                	ld	s1,0(a5)
    80000720:	cc89                	beqz	s1,8000073a <printf+0x190>
      for(; *s; s++)
    80000722:	0004c503          	lbu	a0,0(s1)
    80000726:	d905                	beqz	a0,80000656 <printf+0xac>
        consputc(*s);
    80000728:	00000097          	auipc	ra,0x0
    8000072c:	b6c080e7          	jalr	-1172(ra) # 80000294 <consputc>
      for(; *s; s++)
    80000730:	0485                	addi	s1,s1,1
    80000732:	0004c503          	lbu	a0,0(s1)
    80000736:	f96d                	bnez	a0,80000728 <printf+0x17e>
    80000738:	bf39                	j	80000656 <printf+0xac>
        s = "(null)";
    8000073a:	00008497          	auipc	s1,0x8
    8000073e:	8de48493          	addi	s1,s1,-1826 # 80008018 <etext+0x18>
      for(; *s; s++)
    80000742:	02800513          	li	a0,40
    80000746:	b7cd                	j	80000728 <printf+0x17e>
      consputc('%');
    80000748:	855a                	mv	a0,s6
    8000074a:	00000097          	auipc	ra,0x0
    8000074e:	b4a080e7          	jalr	-1206(ra) # 80000294 <consputc>
      break;
    80000752:	b711                	j	80000656 <printf+0xac>
      consputc('%');
    80000754:	855a                	mv	a0,s6
    80000756:	00000097          	auipc	ra,0x0
    8000075a:	b3e080e7          	jalr	-1218(ra) # 80000294 <consputc>
      consputc(c);
    8000075e:	8526                	mv	a0,s1
    80000760:	00000097          	auipc	ra,0x0
    80000764:	b34080e7          	jalr	-1228(ra) # 80000294 <consputc>
      break;
    80000768:	b5fd                	j	80000656 <printf+0xac>
    8000076a:	74a6                	ld	s1,104(sp)
    8000076c:	7906                	ld	s2,96(sp)
    8000076e:	69e6                	ld	s3,88(sp)
    80000770:	6aa6                	ld	s5,72(sp)
    80000772:	6b06                	ld	s6,64(sp)
    80000774:	7be2                	ld	s7,56(sp)
    80000776:	7c42                	ld	s8,48(sp)
    80000778:	7ca2                	ld	s9,40(sp)
    8000077a:	6de2                	ld	s11,24(sp)
  if(locking)
    8000077c:	020d1263          	bnez	s10,800007a0 <printf+0x1f6>
}
    80000780:	70e6                	ld	ra,120(sp)
    80000782:	7446                	ld	s0,112(sp)
    80000784:	6a46                	ld	s4,80(sp)
    80000786:	7d02                	ld	s10,32(sp)
    80000788:	6129                	addi	sp,sp,192
    8000078a:	8082                	ret
    8000078c:	74a6                	ld	s1,104(sp)
    8000078e:	7906                	ld	s2,96(sp)
    80000790:	69e6                	ld	s3,88(sp)
    80000792:	6aa6                	ld	s5,72(sp)
    80000794:	6b06                	ld	s6,64(sp)
    80000796:	7be2                	ld	s7,56(sp)
    80000798:	7c42                	ld	s8,48(sp)
    8000079a:	7ca2                	ld	s9,40(sp)
    8000079c:	6de2                	ld	s11,24(sp)
    8000079e:	bff9                	j	8000077c <printf+0x1d2>
    release(&pr.lock);
    800007a0:	00013517          	auipc	a0,0x13
    800007a4:	f6850513          	addi	a0,a0,-152 # 80013708 <pr>
    800007a8:	00000097          	auipc	ra,0x0
    800007ac:	544080e7          	jalr	1348(ra) # 80000cec <release>
}
    800007b0:	bfc1                	j	80000780 <printf+0x1d6>

00000000800007b2 <printfinit>:
    ;
}

void
printfinit(void)
{
    800007b2:	1101                	addi	sp,sp,-32
    800007b4:	ec06                	sd	ra,24(sp)
    800007b6:	e822                	sd	s0,16(sp)
    800007b8:	e426                	sd	s1,8(sp)
    800007ba:	1000                	addi	s0,sp,32
  initlock(&pr.lock, "pr");
    800007bc:	00013497          	auipc	s1,0x13
    800007c0:	f4c48493          	addi	s1,s1,-180 # 80013708 <pr>
    800007c4:	00008597          	auipc	a1,0x8
    800007c8:	86c58593          	addi	a1,a1,-1940 # 80008030 <etext+0x30>
    800007cc:	8526                	mv	a0,s1
    800007ce:	00000097          	auipc	ra,0x0
    800007d2:	3da080e7          	jalr	986(ra) # 80000ba8 <initlock>
  pr.locking = 1;
    800007d6:	4785                	li	a5,1
    800007d8:	cc9c                	sw	a5,24(s1)
}
    800007da:	60e2                	ld	ra,24(sp)
    800007dc:	6442                	ld	s0,16(sp)
    800007de:	64a2                	ld	s1,8(sp)
    800007e0:	6105                	addi	sp,sp,32
    800007e2:	8082                	ret

00000000800007e4 <uartinit>:

void uartstart();

void
uartinit(void)
{
    800007e4:	1141                	addi	sp,sp,-16
    800007e6:	e406                	sd	ra,8(sp)
    800007e8:	e022                	sd	s0,0(sp)
    800007ea:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    800007ec:	100007b7          	lui	a5,0x10000
    800007f0:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    800007f4:	10000737          	lui	a4,0x10000
    800007f8:	f8000693          	li	a3,-128
    800007fc:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    80000800:	468d                	li	a3,3
    80000802:	10000637          	lui	a2,0x10000
    80000806:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    8000080a:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    8000080e:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    80000812:	10000737          	lui	a4,0x10000
    80000816:	461d                	li	a2,7
    80000818:	00c70123          	sb	a2,2(a4) # 10000002 <_entry-0x6ffffffe>

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    8000081c:	00d780a3          	sb	a3,1(a5)

  initlock(&uart_tx_lock, "uart");
    80000820:	00008597          	auipc	a1,0x8
    80000824:	81858593          	addi	a1,a1,-2024 # 80008038 <etext+0x38>
    80000828:	00013517          	auipc	a0,0x13
    8000082c:	f0050513          	addi	a0,a0,-256 # 80013728 <uart_tx_lock>
    80000830:	00000097          	auipc	ra,0x0
    80000834:	378080e7          	jalr	888(ra) # 80000ba8 <initlock>
}
    80000838:	60a2                	ld	ra,8(sp)
    8000083a:	6402                	ld	s0,0(sp)
    8000083c:	0141                	addi	sp,sp,16
    8000083e:	8082                	ret

0000000080000840 <uartputc_sync>:
// use interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    80000840:	1101                	addi	sp,sp,-32
    80000842:	ec06                	sd	ra,24(sp)
    80000844:	e822                	sd	s0,16(sp)
    80000846:	e426                	sd	s1,8(sp)
    80000848:	1000                	addi	s0,sp,32
    8000084a:	84aa                	mv	s1,a0
  push_off();
    8000084c:	00000097          	auipc	ra,0x0
    80000850:	3a0080e7          	jalr	928(ra) # 80000bec <push_off>

  if(panicked){
    80000854:	0000b797          	auipc	a5,0xb
    80000858:	c8c7a783          	lw	a5,-884(a5) # 8000b4e0 <panicked>
    8000085c:	eb85                	bnez	a5,8000088c <uartputc_sync+0x4c>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000085e:	10000737          	lui	a4,0x10000
    80000862:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    80000864:	00074783          	lbu	a5,0(a4)
    80000868:	0207f793          	andi	a5,a5,32
    8000086c:	dfe5                	beqz	a5,80000864 <uartputc_sync+0x24>
    ;
  WriteReg(THR, c);
    8000086e:	0ff4f513          	zext.b	a0,s1
    80000872:	100007b7          	lui	a5,0x10000
    80000876:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  pop_off();
    8000087a:	00000097          	auipc	ra,0x0
    8000087e:	412080e7          	jalr	1042(ra) # 80000c8c <pop_off>
}
    80000882:	60e2                	ld	ra,24(sp)
    80000884:	6442                	ld	s0,16(sp)
    80000886:	64a2                	ld	s1,8(sp)
    80000888:	6105                	addi	sp,sp,32
    8000088a:	8082                	ret
    for(;;)
    8000088c:	a001                	j	8000088c <uartputc_sync+0x4c>

000000008000088e <uartstart>:
// called from both the top- and bottom-half.
void
uartstart()
{
  while(1){
    if(uart_tx_w == uart_tx_r){
    8000088e:	0000b797          	auipc	a5,0xb
    80000892:	c5a7b783          	ld	a5,-934(a5) # 8000b4e8 <uart_tx_r>
    80000896:	0000b717          	auipc	a4,0xb
    8000089a:	c5a73703          	ld	a4,-934(a4) # 8000b4f0 <uart_tx_w>
    8000089e:	06f70f63          	beq	a4,a5,8000091c <uartstart+0x8e>
{
    800008a2:	7139                	addi	sp,sp,-64
    800008a4:	fc06                	sd	ra,56(sp)
    800008a6:	f822                	sd	s0,48(sp)
    800008a8:	f426                	sd	s1,40(sp)
    800008aa:	f04a                	sd	s2,32(sp)
    800008ac:	ec4e                	sd	s3,24(sp)
    800008ae:	e852                	sd	s4,16(sp)
    800008b0:	e456                	sd	s5,8(sp)
    800008b2:	e05a                	sd	s6,0(sp)
    800008b4:	0080                	addi	s0,sp,64
      // transmit buffer is empty.
      return;
    }
    
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    800008b6:	10000937          	lui	s2,0x10000
    800008ba:	0915                	addi	s2,s2,5 # 10000005 <_entry-0x6ffffffb>
      // so we cannot give it another byte.
      // it will interrupt when it's ready for a new byte.
      return;
    }
    
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    800008bc:	00013a97          	auipc	s5,0x13
    800008c0:	e6ca8a93          	addi	s5,s5,-404 # 80013728 <uart_tx_lock>
    uart_tx_r += 1;
    800008c4:	0000b497          	auipc	s1,0xb
    800008c8:	c2448493          	addi	s1,s1,-988 # 8000b4e8 <uart_tx_r>
    
    // maybe uartputc() is waiting for space in the buffer.
    wakeup(&uart_tx_r);
    
    WriteReg(THR, c);
    800008cc:	10000a37          	lui	s4,0x10000
    if(uart_tx_w == uart_tx_r){
    800008d0:	0000b997          	auipc	s3,0xb
    800008d4:	c2098993          	addi	s3,s3,-992 # 8000b4f0 <uart_tx_w>
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    800008d8:	00094703          	lbu	a4,0(s2)
    800008dc:	02077713          	andi	a4,a4,32
    800008e0:	c705                	beqz	a4,80000908 <uartstart+0x7a>
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    800008e2:	01f7f713          	andi	a4,a5,31
    800008e6:	9756                	add	a4,a4,s5
    800008e8:	01874b03          	lbu	s6,24(a4)
    uart_tx_r += 1;
    800008ec:	0785                	addi	a5,a5,1
    800008ee:	e09c                	sd	a5,0(s1)
    wakeup(&uart_tx_r);
    800008f0:	8526                	mv	a0,s1
    800008f2:	00002097          	auipc	ra,0x2
    800008f6:	a66080e7          	jalr	-1434(ra) # 80002358 <wakeup>
    WriteReg(THR, c);
    800008fa:	016a0023          	sb	s6,0(s4) # 10000000 <_entry-0x70000000>
    if(uart_tx_w == uart_tx_r){
    800008fe:	609c                	ld	a5,0(s1)
    80000900:	0009b703          	ld	a4,0(s3)
    80000904:	fcf71ae3          	bne	a4,a5,800008d8 <uartstart+0x4a>
  }
}
    80000908:	70e2                	ld	ra,56(sp)
    8000090a:	7442                	ld	s0,48(sp)
    8000090c:	74a2                	ld	s1,40(sp)
    8000090e:	7902                	ld	s2,32(sp)
    80000910:	69e2                	ld	s3,24(sp)
    80000912:	6a42                	ld	s4,16(sp)
    80000914:	6aa2                	ld	s5,8(sp)
    80000916:	6b02                	ld	s6,0(sp)
    80000918:	6121                	addi	sp,sp,64
    8000091a:	8082                	ret
    8000091c:	8082                	ret

000000008000091e <uartputc>:
{
    8000091e:	7179                	addi	sp,sp,-48
    80000920:	f406                	sd	ra,40(sp)
    80000922:	f022                	sd	s0,32(sp)
    80000924:	ec26                	sd	s1,24(sp)
    80000926:	e84a                	sd	s2,16(sp)
    80000928:	e44e                	sd	s3,8(sp)
    8000092a:	e052                	sd	s4,0(sp)
    8000092c:	1800                	addi	s0,sp,48
    8000092e:	8a2a                	mv	s4,a0
  acquire(&uart_tx_lock);
    80000930:	00013517          	auipc	a0,0x13
    80000934:	df850513          	addi	a0,a0,-520 # 80013728 <uart_tx_lock>
    80000938:	00000097          	auipc	ra,0x0
    8000093c:	300080e7          	jalr	768(ra) # 80000c38 <acquire>
  if(panicked){
    80000940:	0000b797          	auipc	a5,0xb
    80000944:	ba07a783          	lw	a5,-1120(a5) # 8000b4e0 <panicked>
    80000948:	e7c9                	bnez	a5,800009d2 <uartputc+0xb4>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    8000094a:	0000b717          	auipc	a4,0xb
    8000094e:	ba673703          	ld	a4,-1114(a4) # 8000b4f0 <uart_tx_w>
    80000952:	0000b797          	auipc	a5,0xb
    80000956:	b967b783          	ld	a5,-1130(a5) # 8000b4e8 <uart_tx_r>
    8000095a:	02078793          	addi	a5,a5,32
    sleep(&uart_tx_r, &uart_tx_lock);
    8000095e:	00013997          	auipc	s3,0x13
    80000962:	dca98993          	addi	s3,s3,-566 # 80013728 <uart_tx_lock>
    80000966:	0000b497          	auipc	s1,0xb
    8000096a:	b8248493          	addi	s1,s1,-1150 # 8000b4e8 <uart_tx_r>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    8000096e:	0000b917          	auipc	s2,0xb
    80000972:	b8290913          	addi	s2,s2,-1150 # 8000b4f0 <uart_tx_w>
    80000976:	00e79f63          	bne	a5,a4,80000994 <uartputc+0x76>
    sleep(&uart_tx_r, &uart_tx_lock);
    8000097a:	85ce                	mv	a1,s3
    8000097c:	8526                	mv	a0,s1
    8000097e:	00002097          	auipc	ra,0x2
    80000982:	976080e7          	jalr	-1674(ra) # 800022f4 <sleep>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    80000986:	00093703          	ld	a4,0(s2)
    8000098a:	609c                	ld	a5,0(s1)
    8000098c:	02078793          	addi	a5,a5,32
    80000990:	fee785e3          	beq	a5,a4,8000097a <uartputc+0x5c>
  uart_tx_buf[uart_tx_w % UART_TX_BUF_SIZE] = c;
    80000994:	00013497          	auipc	s1,0x13
    80000998:	d9448493          	addi	s1,s1,-620 # 80013728 <uart_tx_lock>
    8000099c:	01f77793          	andi	a5,a4,31
    800009a0:	97a6                	add	a5,a5,s1
    800009a2:	01478c23          	sb	s4,24(a5)
  uart_tx_w += 1;
    800009a6:	0705                	addi	a4,a4,1
    800009a8:	0000b797          	auipc	a5,0xb
    800009ac:	b4e7b423          	sd	a4,-1208(a5) # 8000b4f0 <uart_tx_w>
  uartstart();
    800009b0:	00000097          	auipc	ra,0x0
    800009b4:	ede080e7          	jalr	-290(ra) # 8000088e <uartstart>
  release(&uart_tx_lock);
    800009b8:	8526                	mv	a0,s1
    800009ba:	00000097          	auipc	ra,0x0
    800009be:	332080e7          	jalr	818(ra) # 80000cec <release>
}
    800009c2:	70a2                	ld	ra,40(sp)
    800009c4:	7402                	ld	s0,32(sp)
    800009c6:	64e2                	ld	s1,24(sp)
    800009c8:	6942                	ld	s2,16(sp)
    800009ca:	69a2                	ld	s3,8(sp)
    800009cc:	6a02                	ld	s4,0(sp)
    800009ce:	6145                	addi	sp,sp,48
    800009d0:	8082                	ret
    for(;;)
    800009d2:	a001                	j	800009d2 <uartputc+0xb4>

00000000800009d4 <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    800009d4:	1141                	addi	sp,sp,-16
    800009d6:	e422                	sd	s0,8(sp)
    800009d8:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & 0x01){
    800009da:	100007b7          	lui	a5,0x10000
    800009de:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    800009e0:	0007c783          	lbu	a5,0(a5)
    800009e4:	8b85                	andi	a5,a5,1
    800009e6:	cb81                	beqz	a5,800009f6 <uartgetc+0x22>
    // input data is ready.
    return ReadReg(RHR);
    800009e8:	100007b7          	lui	a5,0x10000
    800009ec:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    800009f0:	6422                	ld	s0,8(sp)
    800009f2:	0141                	addi	sp,sp,16
    800009f4:	8082                	ret
    return -1;
    800009f6:	557d                	li	a0,-1
    800009f8:	bfe5                	j	800009f0 <uartgetc+0x1c>

00000000800009fa <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009fa:	1101                	addi	sp,sp,-32
    800009fc:	ec06                	sd	ra,24(sp)
    800009fe:	e822                	sd	s0,16(sp)
    80000a00:	e426                	sd	s1,8(sp)
    80000a02:	1000                	addi	s0,sp,32
  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    80000a04:	54fd                	li	s1,-1
    80000a06:	a029                	j	80000a10 <uartintr+0x16>
      break;
    consoleintr(c);
    80000a08:	00000097          	auipc	ra,0x0
    80000a0c:	8ce080e7          	jalr	-1842(ra) # 800002d6 <consoleintr>
    int c = uartgetc();
    80000a10:	00000097          	auipc	ra,0x0
    80000a14:	fc4080e7          	jalr	-60(ra) # 800009d4 <uartgetc>
    if(c == -1)
    80000a18:	fe9518e3          	bne	a0,s1,80000a08 <uartintr+0xe>
  }

  // send buffered characters.
  acquire(&uart_tx_lock);
    80000a1c:	00013497          	auipc	s1,0x13
    80000a20:	d0c48493          	addi	s1,s1,-756 # 80013728 <uart_tx_lock>
    80000a24:	8526                	mv	a0,s1
    80000a26:	00000097          	auipc	ra,0x0
    80000a2a:	212080e7          	jalr	530(ra) # 80000c38 <acquire>
  uartstart();
    80000a2e:	00000097          	auipc	ra,0x0
    80000a32:	e60080e7          	jalr	-416(ra) # 8000088e <uartstart>
  release(&uart_tx_lock);
    80000a36:	8526                	mv	a0,s1
    80000a38:	00000097          	auipc	ra,0x0
    80000a3c:	2b4080e7          	jalr	692(ra) # 80000cec <release>
}
    80000a40:	60e2                	ld	ra,24(sp)
    80000a42:	6442                	ld	s0,16(sp)
    80000a44:	64a2                	ld	s1,8(sp)
    80000a46:	6105                	addi	sp,sp,32
    80000a48:	8082                	ret

0000000080000a4a <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a4a:	1101                	addi	sp,sp,-32
    80000a4c:	ec06                	sd	ra,24(sp)
    80000a4e:	e822                	sd	s0,16(sp)
    80000a50:	e426                	sd	s1,8(sp)
    80000a52:	e04a                	sd	s2,0(sp)
    80000a54:	1000                	addi	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000a56:	03451793          	slli	a5,a0,0x34
    80000a5a:	ebb9                	bnez	a5,80000ab0 <kfree+0x66>
    80000a5c:	84aa                	mv	s1,a0
    80000a5e:	00027797          	auipc	a5,0x27
    80000a62:	13278793          	addi	a5,a5,306 # 80027b90 <end>
    80000a66:	04f56563          	bltu	a0,a5,80000ab0 <kfree+0x66>
    80000a6a:	47c5                	li	a5,17
    80000a6c:	07ee                	slli	a5,a5,0x1b
    80000a6e:	04f57163          	bgeu	a0,a5,80000ab0 <kfree+0x66>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a72:	6605                	lui	a2,0x1
    80000a74:	4585                	li	a1,1
    80000a76:	00000097          	auipc	ra,0x0
    80000a7a:	2be080e7          	jalr	702(ra) # 80000d34 <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    80000a7e:	00013917          	auipc	s2,0x13
    80000a82:	ce290913          	addi	s2,s2,-798 # 80013760 <kmem>
    80000a86:	854a                	mv	a0,s2
    80000a88:	00000097          	auipc	ra,0x0
    80000a8c:	1b0080e7          	jalr	432(ra) # 80000c38 <acquire>
  r->next = kmem.freelist;
    80000a90:	01893783          	ld	a5,24(s2)
    80000a94:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000a96:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000a9a:	854a                	mv	a0,s2
    80000a9c:	00000097          	auipc	ra,0x0
    80000aa0:	250080e7          	jalr	592(ra) # 80000cec <release>
}
    80000aa4:	60e2                	ld	ra,24(sp)
    80000aa6:	6442                	ld	s0,16(sp)
    80000aa8:	64a2                	ld	s1,8(sp)
    80000aaa:	6902                	ld	s2,0(sp)
    80000aac:	6105                	addi	sp,sp,32
    80000aae:	8082                	ret
    panic("kfree");
    80000ab0:	00007517          	auipc	a0,0x7
    80000ab4:	59050513          	addi	a0,a0,1424 # 80008040 <etext+0x40>
    80000ab8:	00000097          	auipc	ra,0x0
    80000abc:	aa8080e7          	jalr	-1368(ra) # 80000560 <panic>

0000000080000ac0 <freerange>:
{
    80000ac0:	7179                	addi	sp,sp,-48
    80000ac2:	f406                	sd	ra,40(sp)
    80000ac4:	f022                	sd	s0,32(sp)
    80000ac6:	ec26                	sd	s1,24(sp)
    80000ac8:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000aca:	6785                	lui	a5,0x1
    80000acc:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000ad0:	00e504b3          	add	s1,a0,a4
    80000ad4:	777d                	lui	a4,0xfffff
    80000ad6:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ad8:	94be                	add	s1,s1,a5
    80000ada:	0295e463          	bltu	a1,s1,80000b02 <freerange+0x42>
    80000ade:	e84a                	sd	s2,16(sp)
    80000ae0:	e44e                	sd	s3,8(sp)
    80000ae2:	e052                	sd	s4,0(sp)
    80000ae4:	892e                	mv	s2,a1
    kfree(p);
    80000ae6:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ae8:	6985                	lui	s3,0x1
    kfree(p);
    80000aea:	01448533          	add	a0,s1,s4
    80000aee:	00000097          	auipc	ra,0x0
    80000af2:	f5c080e7          	jalr	-164(ra) # 80000a4a <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000af6:	94ce                	add	s1,s1,s3
    80000af8:	fe9979e3          	bgeu	s2,s1,80000aea <freerange+0x2a>
    80000afc:	6942                	ld	s2,16(sp)
    80000afe:	69a2                	ld	s3,8(sp)
    80000b00:	6a02                	ld	s4,0(sp)
}
    80000b02:	70a2                	ld	ra,40(sp)
    80000b04:	7402                	ld	s0,32(sp)
    80000b06:	64e2                	ld	s1,24(sp)
    80000b08:	6145                	addi	sp,sp,48
    80000b0a:	8082                	ret

0000000080000b0c <kinit>:
{
    80000b0c:	1141                	addi	sp,sp,-16
    80000b0e:	e406                	sd	ra,8(sp)
    80000b10:	e022                	sd	s0,0(sp)
    80000b12:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000b14:	00007597          	auipc	a1,0x7
    80000b18:	53458593          	addi	a1,a1,1332 # 80008048 <etext+0x48>
    80000b1c:	00013517          	auipc	a0,0x13
    80000b20:	c4450513          	addi	a0,a0,-956 # 80013760 <kmem>
    80000b24:	00000097          	auipc	ra,0x0
    80000b28:	084080e7          	jalr	132(ra) # 80000ba8 <initlock>
  freerange(end, (void*)PHYSTOP);
    80000b2c:	45c5                	li	a1,17
    80000b2e:	05ee                	slli	a1,a1,0x1b
    80000b30:	00027517          	auipc	a0,0x27
    80000b34:	06050513          	addi	a0,a0,96 # 80027b90 <end>
    80000b38:	00000097          	auipc	ra,0x0
    80000b3c:	f88080e7          	jalr	-120(ra) # 80000ac0 <freerange>
}
    80000b40:	60a2                	ld	ra,8(sp)
    80000b42:	6402                	ld	s0,0(sp)
    80000b44:	0141                	addi	sp,sp,16
    80000b46:	8082                	ret

0000000080000b48 <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b48:	1101                	addi	sp,sp,-32
    80000b4a:	ec06                	sd	ra,24(sp)
    80000b4c:	e822                	sd	s0,16(sp)
    80000b4e:	e426                	sd	s1,8(sp)
    80000b50:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b52:	00013497          	auipc	s1,0x13
    80000b56:	c0e48493          	addi	s1,s1,-1010 # 80013760 <kmem>
    80000b5a:	8526                	mv	a0,s1
    80000b5c:	00000097          	auipc	ra,0x0
    80000b60:	0dc080e7          	jalr	220(ra) # 80000c38 <acquire>
  r = kmem.freelist;
    80000b64:	6c84                	ld	s1,24(s1)
  if(r)
    80000b66:	c885                	beqz	s1,80000b96 <kalloc+0x4e>
    kmem.freelist = r->next;
    80000b68:	609c                	ld	a5,0(s1)
    80000b6a:	00013517          	auipc	a0,0x13
    80000b6e:	bf650513          	addi	a0,a0,-1034 # 80013760 <kmem>
    80000b72:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000b74:	00000097          	auipc	ra,0x0
    80000b78:	178080e7          	jalr	376(ra) # 80000cec <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000b7c:	6605                	lui	a2,0x1
    80000b7e:	4595                	li	a1,5
    80000b80:	8526                	mv	a0,s1
    80000b82:	00000097          	auipc	ra,0x0
    80000b86:	1b2080e7          	jalr	434(ra) # 80000d34 <memset>
  return (void*)r;
}
    80000b8a:	8526                	mv	a0,s1
    80000b8c:	60e2                	ld	ra,24(sp)
    80000b8e:	6442                	ld	s0,16(sp)
    80000b90:	64a2                	ld	s1,8(sp)
    80000b92:	6105                	addi	sp,sp,32
    80000b94:	8082                	ret
  release(&kmem.lock);
    80000b96:	00013517          	auipc	a0,0x13
    80000b9a:	bca50513          	addi	a0,a0,-1078 # 80013760 <kmem>
    80000b9e:	00000097          	auipc	ra,0x0
    80000ba2:	14e080e7          	jalr	334(ra) # 80000cec <release>
  if(r)
    80000ba6:	b7d5                	j	80000b8a <kalloc+0x42>

0000000080000ba8 <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000ba8:	1141                	addi	sp,sp,-16
    80000baa:	e422                	sd	s0,8(sp)
    80000bac:	0800                	addi	s0,sp,16
  lk->name = name;
    80000bae:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000bb0:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000bb4:	00053823          	sd	zero,16(a0)
}
    80000bb8:	6422                	ld	s0,8(sp)
    80000bba:	0141                	addi	sp,sp,16
    80000bbc:	8082                	ret

0000000080000bbe <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000bbe:	411c                	lw	a5,0(a0)
    80000bc0:	e399                	bnez	a5,80000bc6 <holding+0x8>
    80000bc2:	4501                	li	a0,0
  return r;
}
    80000bc4:	8082                	ret
{
    80000bc6:	1101                	addi	sp,sp,-32
    80000bc8:	ec06                	sd	ra,24(sp)
    80000bca:	e822                	sd	s0,16(sp)
    80000bcc:	e426                	sd	s1,8(sp)
    80000bce:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000bd0:	6904                	ld	s1,16(a0)
    80000bd2:	00001097          	auipc	ra,0x1
    80000bd6:	e88080e7          	jalr	-376(ra) # 80001a5a <mycpu>
    80000bda:	40a48533          	sub	a0,s1,a0
    80000bde:	00153513          	seqz	a0,a0
}
    80000be2:	60e2                	ld	ra,24(sp)
    80000be4:	6442                	ld	s0,16(sp)
    80000be6:	64a2                	ld	s1,8(sp)
    80000be8:	6105                	addi	sp,sp,32
    80000bea:	8082                	ret

0000000080000bec <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000bec:	1101                	addi	sp,sp,-32
    80000bee:	ec06                	sd	ra,24(sp)
    80000bf0:	e822                	sd	s0,16(sp)
    80000bf2:	e426                	sd	s1,8(sp)
    80000bf4:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000bf6:	100024f3          	csrr	s1,sstatus
    80000bfa:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000bfe:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000c00:	10079073          	csrw	sstatus,a5
  int old = intr_get();

  intr_off();
  if(mycpu()->noff == 0)
    80000c04:	00001097          	auipc	ra,0x1
    80000c08:	e56080e7          	jalr	-426(ra) # 80001a5a <mycpu>
    80000c0c:	5d3c                	lw	a5,120(a0)
    80000c0e:	cf89                	beqz	a5,80000c28 <push_off+0x3c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c10:	00001097          	auipc	ra,0x1
    80000c14:	e4a080e7          	jalr	-438(ra) # 80001a5a <mycpu>
    80000c18:	5d3c                	lw	a5,120(a0)
    80000c1a:	2785                	addiw	a5,a5,1
    80000c1c:	dd3c                	sw	a5,120(a0)
}
    80000c1e:	60e2                	ld	ra,24(sp)
    80000c20:	6442                	ld	s0,16(sp)
    80000c22:	64a2                	ld	s1,8(sp)
    80000c24:	6105                	addi	sp,sp,32
    80000c26:	8082                	ret
    mycpu()->intena = old;
    80000c28:	00001097          	auipc	ra,0x1
    80000c2c:	e32080e7          	jalr	-462(ra) # 80001a5a <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000c30:	8085                	srli	s1,s1,0x1
    80000c32:	8885                	andi	s1,s1,1
    80000c34:	dd64                	sw	s1,124(a0)
    80000c36:	bfe9                	j	80000c10 <push_off+0x24>

0000000080000c38 <acquire>:
{
    80000c38:	1101                	addi	sp,sp,-32
    80000c3a:	ec06                	sd	ra,24(sp)
    80000c3c:	e822                	sd	s0,16(sp)
    80000c3e:	e426                	sd	s1,8(sp)
    80000c40:	1000                	addi	s0,sp,32
    80000c42:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000c44:	00000097          	auipc	ra,0x0
    80000c48:	fa8080e7          	jalr	-88(ra) # 80000bec <push_off>
  if(holding(lk))
    80000c4c:	8526                	mv	a0,s1
    80000c4e:	00000097          	auipc	ra,0x0
    80000c52:	f70080e7          	jalr	-144(ra) # 80000bbe <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000c56:	4705                	li	a4,1
  if(holding(lk))
    80000c58:	e115                	bnez	a0,80000c7c <acquire+0x44>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000c5a:	87ba                	mv	a5,a4
    80000c5c:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000c60:	2781                	sext.w	a5,a5
    80000c62:	ffe5                	bnez	a5,80000c5a <acquire+0x22>
  __sync_synchronize();
    80000c64:	0330000f          	fence	rw,rw
  lk->cpu = mycpu();
    80000c68:	00001097          	auipc	ra,0x1
    80000c6c:	df2080e7          	jalr	-526(ra) # 80001a5a <mycpu>
    80000c70:	e888                	sd	a0,16(s1)
}
    80000c72:	60e2                	ld	ra,24(sp)
    80000c74:	6442                	ld	s0,16(sp)
    80000c76:	64a2                	ld	s1,8(sp)
    80000c78:	6105                	addi	sp,sp,32
    80000c7a:	8082                	ret
    panic("acquire");
    80000c7c:	00007517          	auipc	a0,0x7
    80000c80:	3d450513          	addi	a0,a0,980 # 80008050 <etext+0x50>
    80000c84:	00000097          	auipc	ra,0x0
    80000c88:	8dc080e7          	jalr	-1828(ra) # 80000560 <panic>

0000000080000c8c <pop_off>:

void
pop_off(void)
{
    80000c8c:	1141                	addi	sp,sp,-16
    80000c8e:	e406                	sd	ra,8(sp)
    80000c90:	e022                	sd	s0,0(sp)
    80000c92:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c94:	00001097          	auipc	ra,0x1
    80000c98:	dc6080e7          	jalr	-570(ra) # 80001a5a <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c9c:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000ca0:	8b89                	andi	a5,a5,2
  if(intr_get())
    80000ca2:	e78d                	bnez	a5,80000ccc <pop_off+0x40>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000ca4:	5d3c                	lw	a5,120(a0)
    80000ca6:	02f05b63          	blez	a5,80000cdc <pop_off+0x50>
    panic("pop_off");
  c->noff -= 1;
    80000caa:	37fd                	addiw	a5,a5,-1
    80000cac:	0007871b          	sext.w	a4,a5
    80000cb0:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000cb2:	eb09                	bnez	a4,80000cc4 <pop_off+0x38>
    80000cb4:	5d7c                	lw	a5,124(a0)
    80000cb6:	c799                	beqz	a5,80000cc4 <pop_off+0x38>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000cb8:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000cbc:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000cc0:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000cc4:	60a2                	ld	ra,8(sp)
    80000cc6:	6402                	ld	s0,0(sp)
    80000cc8:	0141                	addi	sp,sp,16
    80000cca:	8082                	ret
    panic("pop_off - interruptible");
    80000ccc:	00007517          	auipc	a0,0x7
    80000cd0:	38c50513          	addi	a0,a0,908 # 80008058 <etext+0x58>
    80000cd4:	00000097          	auipc	ra,0x0
    80000cd8:	88c080e7          	jalr	-1908(ra) # 80000560 <panic>
    panic("pop_off");
    80000cdc:	00007517          	auipc	a0,0x7
    80000ce0:	39450513          	addi	a0,a0,916 # 80008070 <etext+0x70>
    80000ce4:	00000097          	auipc	ra,0x0
    80000ce8:	87c080e7          	jalr	-1924(ra) # 80000560 <panic>

0000000080000cec <release>:
{
    80000cec:	1101                	addi	sp,sp,-32
    80000cee:	ec06                	sd	ra,24(sp)
    80000cf0:	e822                	sd	s0,16(sp)
    80000cf2:	e426                	sd	s1,8(sp)
    80000cf4:	1000                	addi	s0,sp,32
    80000cf6:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000cf8:	00000097          	auipc	ra,0x0
    80000cfc:	ec6080e7          	jalr	-314(ra) # 80000bbe <holding>
    80000d00:	c115                	beqz	a0,80000d24 <release+0x38>
  lk->cpu = 0;
    80000d02:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000d06:	0330000f          	fence	rw,rw
  __sync_lock_release(&lk->locked);
    80000d0a:	0310000f          	fence	rw,w
    80000d0e:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000d12:	00000097          	auipc	ra,0x0
    80000d16:	f7a080e7          	jalr	-134(ra) # 80000c8c <pop_off>
}
    80000d1a:	60e2                	ld	ra,24(sp)
    80000d1c:	6442                	ld	s0,16(sp)
    80000d1e:	64a2                	ld	s1,8(sp)
    80000d20:	6105                	addi	sp,sp,32
    80000d22:	8082                	ret
    panic("release");
    80000d24:	00007517          	auipc	a0,0x7
    80000d28:	35450513          	addi	a0,a0,852 # 80008078 <etext+0x78>
    80000d2c:	00000097          	auipc	ra,0x0
    80000d30:	834080e7          	jalr	-1996(ra) # 80000560 <panic>

0000000080000d34 <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000d34:	1141                	addi	sp,sp,-16
    80000d36:	e422                	sd	s0,8(sp)
    80000d38:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000d3a:	ca19                	beqz	a2,80000d50 <memset+0x1c>
    80000d3c:	87aa                	mv	a5,a0
    80000d3e:	1602                	slli	a2,a2,0x20
    80000d40:	9201                	srli	a2,a2,0x20
    80000d42:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000d46:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000d4a:	0785                	addi	a5,a5,1
    80000d4c:	fee79de3          	bne	a5,a4,80000d46 <memset+0x12>
  }
  return dst;
}
    80000d50:	6422                	ld	s0,8(sp)
    80000d52:	0141                	addi	sp,sp,16
    80000d54:	8082                	ret

0000000080000d56 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000d56:	1141                	addi	sp,sp,-16
    80000d58:	e422                	sd	s0,8(sp)
    80000d5a:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000d5c:	ca05                	beqz	a2,80000d8c <memcmp+0x36>
    80000d5e:	fff6069b          	addiw	a3,a2,-1 # fff <_entry-0x7ffff001>
    80000d62:	1682                	slli	a3,a3,0x20
    80000d64:	9281                	srli	a3,a3,0x20
    80000d66:	0685                	addi	a3,a3,1
    80000d68:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    80000d6a:	00054783          	lbu	a5,0(a0)
    80000d6e:	0005c703          	lbu	a4,0(a1)
    80000d72:	00e79863          	bne	a5,a4,80000d82 <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000d76:	0505                	addi	a0,a0,1
    80000d78:	0585                	addi	a1,a1,1
  while(n-- > 0){
    80000d7a:	fed518e3          	bne	a0,a3,80000d6a <memcmp+0x14>
  }

  return 0;
    80000d7e:	4501                	li	a0,0
    80000d80:	a019                	j	80000d86 <memcmp+0x30>
      return *s1 - *s2;
    80000d82:	40e7853b          	subw	a0,a5,a4
}
    80000d86:	6422                	ld	s0,8(sp)
    80000d88:	0141                	addi	sp,sp,16
    80000d8a:	8082                	ret
  return 0;
    80000d8c:	4501                	li	a0,0
    80000d8e:	bfe5                	j	80000d86 <memcmp+0x30>

0000000080000d90 <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000d90:	1141                	addi	sp,sp,-16
    80000d92:	e422                	sd	s0,8(sp)
    80000d94:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    80000d96:	c205                	beqz	a2,80000db6 <memmove+0x26>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000d98:	02a5e263          	bltu	a1,a0,80000dbc <memmove+0x2c>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000d9c:	1602                	slli	a2,a2,0x20
    80000d9e:	9201                	srli	a2,a2,0x20
    80000da0:	00c587b3          	add	a5,a1,a2
{
    80000da4:	872a                	mv	a4,a0
      *d++ = *s++;
    80000da6:	0585                	addi	a1,a1,1
    80000da8:	0705                	addi	a4,a4,1 # fffffffffffff001 <end+0xffffffff7ffd7471>
    80000daa:	fff5c683          	lbu	a3,-1(a1)
    80000dae:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80000db2:	feb79ae3          	bne	a5,a1,80000da6 <memmove+0x16>

  return dst;
}
    80000db6:	6422                	ld	s0,8(sp)
    80000db8:	0141                	addi	sp,sp,16
    80000dba:	8082                	ret
  if(s < d && s + n > d){
    80000dbc:	02061693          	slli	a3,a2,0x20
    80000dc0:	9281                	srli	a3,a3,0x20
    80000dc2:	00d58733          	add	a4,a1,a3
    80000dc6:	fce57be3          	bgeu	a0,a4,80000d9c <memmove+0xc>
    d += n;
    80000dca:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80000dcc:	fff6079b          	addiw	a5,a2,-1
    80000dd0:	1782                	slli	a5,a5,0x20
    80000dd2:	9381                	srli	a5,a5,0x20
    80000dd4:	fff7c793          	not	a5,a5
    80000dd8:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000dda:	177d                	addi	a4,a4,-1
    80000ddc:	16fd                	addi	a3,a3,-1
    80000dde:	00074603          	lbu	a2,0(a4)
    80000de2:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    80000de6:	fef71ae3          	bne	a4,a5,80000dda <memmove+0x4a>
    80000dea:	b7f1                	j	80000db6 <memmove+0x26>

0000000080000dec <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000dec:	1141                	addi	sp,sp,-16
    80000dee:	e406                	sd	ra,8(sp)
    80000df0:	e022                	sd	s0,0(sp)
    80000df2:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000df4:	00000097          	auipc	ra,0x0
    80000df8:	f9c080e7          	jalr	-100(ra) # 80000d90 <memmove>
}
    80000dfc:	60a2                	ld	ra,8(sp)
    80000dfe:	6402                	ld	s0,0(sp)
    80000e00:	0141                	addi	sp,sp,16
    80000e02:	8082                	ret

0000000080000e04 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000e04:	1141                	addi	sp,sp,-16
    80000e06:	e422                	sd	s0,8(sp)
    80000e08:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000e0a:	ce11                	beqz	a2,80000e26 <strncmp+0x22>
    80000e0c:	00054783          	lbu	a5,0(a0)
    80000e10:	cf89                	beqz	a5,80000e2a <strncmp+0x26>
    80000e12:	0005c703          	lbu	a4,0(a1)
    80000e16:	00f71a63          	bne	a4,a5,80000e2a <strncmp+0x26>
    n--, p++, q++;
    80000e1a:	367d                	addiw	a2,a2,-1
    80000e1c:	0505                	addi	a0,a0,1
    80000e1e:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000e20:	f675                	bnez	a2,80000e0c <strncmp+0x8>
  if(n == 0)
    return 0;
    80000e22:	4501                	li	a0,0
    80000e24:	a801                	j	80000e34 <strncmp+0x30>
    80000e26:	4501                	li	a0,0
    80000e28:	a031                	j	80000e34 <strncmp+0x30>
  return (uchar)*p - (uchar)*q;
    80000e2a:	00054503          	lbu	a0,0(a0)
    80000e2e:	0005c783          	lbu	a5,0(a1)
    80000e32:	9d1d                	subw	a0,a0,a5
}
    80000e34:	6422                	ld	s0,8(sp)
    80000e36:	0141                	addi	sp,sp,16
    80000e38:	8082                	ret

0000000080000e3a <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000e3a:	1141                	addi	sp,sp,-16
    80000e3c:	e422                	sd	s0,8(sp)
    80000e3e:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000e40:	87aa                	mv	a5,a0
    80000e42:	86b2                	mv	a3,a2
    80000e44:	367d                	addiw	a2,a2,-1
    80000e46:	02d05563          	blez	a3,80000e70 <strncpy+0x36>
    80000e4a:	0785                	addi	a5,a5,1
    80000e4c:	0005c703          	lbu	a4,0(a1)
    80000e50:	fee78fa3          	sb	a4,-1(a5)
    80000e54:	0585                	addi	a1,a1,1
    80000e56:	f775                	bnez	a4,80000e42 <strncpy+0x8>
    ;
  while(n-- > 0)
    80000e58:	873e                	mv	a4,a5
    80000e5a:	9fb5                	addw	a5,a5,a3
    80000e5c:	37fd                	addiw	a5,a5,-1
    80000e5e:	00c05963          	blez	a2,80000e70 <strncpy+0x36>
    *s++ = 0;
    80000e62:	0705                	addi	a4,a4,1
    80000e64:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    80000e68:	40e786bb          	subw	a3,a5,a4
    80000e6c:	fed04be3          	bgtz	a3,80000e62 <strncpy+0x28>
  return os;
}
    80000e70:	6422                	ld	s0,8(sp)
    80000e72:	0141                	addi	sp,sp,16
    80000e74:	8082                	ret

0000000080000e76 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000e76:	1141                	addi	sp,sp,-16
    80000e78:	e422                	sd	s0,8(sp)
    80000e7a:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000e7c:	02c05363          	blez	a2,80000ea2 <safestrcpy+0x2c>
    80000e80:	fff6069b          	addiw	a3,a2,-1
    80000e84:	1682                	slli	a3,a3,0x20
    80000e86:	9281                	srli	a3,a3,0x20
    80000e88:	96ae                	add	a3,a3,a1
    80000e8a:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000e8c:	00d58963          	beq	a1,a3,80000e9e <safestrcpy+0x28>
    80000e90:	0585                	addi	a1,a1,1
    80000e92:	0785                	addi	a5,a5,1
    80000e94:	fff5c703          	lbu	a4,-1(a1)
    80000e98:	fee78fa3          	sb	a4,-1(a5)
    80000e9c:	fb65                	bnez	a4,80000e8c <safestrcpy+0x16>
    ;
  *s = 0;
    80000e9e:	00078023          	sb	zero,0(a5)
  return os;
}
    80000ea2:	6422                	ld	s0,8(sp)
    80000ea4:	0141                	addi	sp,sp,16
    80000ea6:	8082                	ret

0000000080000ea8 <strlen>:

int
strlen(const char *s)
{
    80000ea8:	1141                	addi	sp,sp,-16
    80000eaa:	e422                	sd	s0,8(sp)
    80000eac:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000eae:	00054783          	lbu	a5,0(a0)
    80000eb2:	cf91                	beqz	a5,80000ece <strlen+0x26>
    80000eb4:	0505                	addi	a0,a0,1
    80000eb6:	87aa                	mv	a5,a0
    80000eb8:	86be                	mv	a3,a5
    80000eba:	0785                	addi	a5,a5,1
    80000ebc:	fff7c703          	lbu	a4,-1(a5)
    80000ec0:	ff65                	bnez	a4,80000eb8 <strlen+0x10>
    80000ec2:	40a6853b          	subw	a0,a3,a0
    80000ec6:	2505                	addiw	a0,a0,1
    ;
  return n;
}
    80000ec8:	6422                	ld	s0,8(sp)
    80000eca:	0141                	addi	sp,sp,16
    80000ecc:	8082                	ret
  for(n = 0; s[n]; n++)
    80000ece:	4501                	li	a0,0
    80000ed0:	bfe5                	j	80000ec8 <strlen+0x20>

0000000080000ed2 <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000ed2:	1141                	addi	sp,sp,-16
    80000ed4:	e406                	sd	ra,8(sp)
    80000ed6:	e022                	sd	s0,0(sp)
    80000ed8:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80000eda:	00001097          	auipc	ra,0x1
    80000ede:	b70080e7          	jalr	-1168(ra) # 80001a4a <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000ee2:	0000a717          	auipc	a4,0xa
    80000ee6:	61670713          	addi	a4,a4,1558 # 8000b4f8 <started>
  if(cpuid() == 0){
    80000eea:	c139                	beqz	a0,80000f30 <main+0x5e>
    while(started == 0)
    80000eec:	431c                	lw	a5,0(a4)
    80000eee:	2781                	sext.w	a5,a5
    80000ef0:	dff5                	beqz	a5,80000eec <main+0x1a>
      ;
    __sync_synchronize();
    80000ef2:	0330000f          	fence	rw,rw
    printf("hart %d starting\n", cpuid());
    80000ef6:	00001097          	auipc	ra,0x1
    80000efa:	b54080e7          	jalr	-1196(ra) # 80001a4a <cpuid>
    80000efe:	85aa                	mv	a1,a0
    80000f00:	00007517          	auipc	a0,0x7
    80000f04:	19850513          	addi	a0,a0,408 # 80008098 <etext+0x98>
    80000f08:	fffff097          	auipc	ra,0xfffff
    80000f0c:	6a2080e7          	jalr	1698(ra) # 800005aa <printf>
    kvminithart();    // turn on paging
    80000f10:	00000097          	auipc	ra,0x0
    80000f14:	0d8080e7          	jalr	216(ra) # 80000fe8 <kvminithart>
    trapinithart();   // install kernel trap vector
    80000f18:	00002097          	auipc	ra,0x2
    80000f1c:	bc2080e7          	jalr	-1086(ra) # 80002ada <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000f20:	00005097          	auipc	ra,0x5
    80000f24:	5a4080e7          	jalr	1444(ra) # 800064c4 <plicinithart>
  }

  scheduler();        
    80000f28:	00001097          	auipc	ra,0x1
    80000f2c:	0f8080e7          	jalr	248(ra) # 80002020 <scheduler>
    consoleinit();
    80000f30:	fffff097          	auipc	ra,0xfffff
    80000f34:	540080e7          	jalr	1344(ra) # 80000470 <consoleinit>
    printfinit();
    80000f38:	00000097          	auipc	ra,0x0
    80000f3c:	87a080e7          	jalr	-1926(ra) # 800007b2 <printfinit>
    printf("\n");
    80000f40:	00007517          	auipc	a0,0x7
    80000f44:	0d050513          	addi	a0,a0,208 # 80008010 <etext+0x10>
    80000f48:	fffff097          	auipc	ra,0xfffff
    80000f4c:	662080e7          	jalr	1634(ra) # 800005aa <printf>
    printf("xv6 kernel is booting\n");
    80000f50:	00007517          	auipc	a0,0x7
    80000f54:	13050513          	addi	a0,a0,304 # 80008080 <etext+0x80>
    80000f58:	fffff097          	auipc	ra,0xfffff
    80000f5c:	652080e7          	jalr	1618(ra) # 800005aa <printf>
    printf("\n");
    80000f60:	00007517          	auipc	a0,0x7
    80000f64:	0b050513          	addi	a0,a0,176 # 80008010 <etext+0x10>
    80000f68:	fffff097          	auipc	ra,0xfffff
    80000f6c:	642080e7          	jalr	1602(ra) # 800005aa <printf>
    kinit();         // physical page allocator
    80000f70:	00000097          	auipc	ra,0x0
    80000f74:	b9c080e7          	jalr	-1124(ra) # 80000b0c <kinit>
    kvminit();       // create kernel page table
    80000f78:	00000097          	auipc	ra,0x0
    80000f7c:	326080e7          	jalr	806(ra) # 8000129e <kvminit>
    kvminithart();   // turn on paging
    80000f80:	00000097          	auipc	ra,0x0
    80000f84:	068080e7          	jalr	104(ra) # 80000fe8 <kvminithart>
    procinit();      // process table
    80000f88:	00001097          	auipc	ra,0x1
    80000f8c:	a00080e7          	jalr	-1536(ra) # 80001988 <procinit>
    trapinit();      // trap vectors
    80000f90:	00002097          	auipc	ra,0x2
    80000f94:	b22080e7          	jalr	-1246(ra) # 80002ab2 <trapinit>
    trapinithart();  // install kernel trap vector
    80000f98:	00002097          	auipc	ra,0x2
    80000f9c:	b42080e7          	jalr	-1214(ra) # 80002ada <trapinithart>
    plicinit();      // set up interrupt controller
    80000fa0:	00005097          	auipc	ra,0x5
    80000fa4:	50a080e7          	jalr	1290(ra) # 800064aa <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000fa8:	00005097          	auipc	ra,0x5
    80000fac:	51c080e7          	jalr	1308(ra) # 800064c4 <plicinithart>
    binit();         // buffer cache
    80000fb0:	00002097          	auipc	ra,0x2
    80000fb4:	5e8080e7          	jalr	1512(ra) # 80003598 <binit>
    iinit();         // inode table
    80000fb8:	00003097          	auipc	ra,0x3
    80000fbc:	c9e080e7          	jalr	-866(ra) # 80003c56 <iinit>
    fileinit();      // file table
    80000fc0:	00004097          	auipc	ra,0x4
    80000fc4:	c4e080e7          	jalr	-946(ra) # 80004c0e <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000fc8:	00005097          	auipc	ra,0x5
    80000fcc:	604080e7          	jalr	1540(ra) # 800065cc <virtio_disk_init>
    userinit();      // first user process
    80000fd0:	00001097          	auipc	ra,0x1
    80000fd4:	df4080e7          	jalr	-524(ra) # 80001dc4 <userinit>
    __sync_synchronize();
    80000fd8:	0330000f          	fence	rw,rw
    started = 1;
    80000fdc:	4785                	li	a5,1
    80000fde:	0000a717          	auipc	a4,0xa
    80000fe2:	50f72d23          	sw	a5,1306(a4) # 8000b4f8 <started>
    80000fe6:	b789                	j	80000f28 <main+0x56>

0000000080000fe8 <kvminithart>:

// Switch h/w page table register to the kernel's page table,
// and enable paging.
void
kvminithart()
{
    80000fe8:	1141                	addi	sp,sp,-16
    80000fea:	e422                	sd	s0,8(sp)
    80000fec:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    80000fee:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000ff2:	0000a797          	auipc	a5,0xa
    80000ff6:	50e7b783          	ld	a5,1294(a5) # 8000b500 <kernel_pagetable>
    80000ffa:	83b1                	srli	a5,a5,0xc
    80000ffc:	577d                	li	a4,-1
    80000ffe:	177e                	slli	a4,a4,0x3f
    80001000:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80001002:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    80001006:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    8000100a:	6422                	ld	s0,8(sp)
    8000100c:	0141                	addi	sp,sp,16
    8000100e:	8082                	ret

0000000080001010 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80001010:	7139                	addi	sp,sp,-64
    80001012:	fc06                	sd	ra,56(sp)
    80001014:	f822                	sd	s0,48(sp)
    80001016:	f426                	sd	s1,40(sp)
    80001018:	f04a                	sd	s2,32(sp)
    8000101a:	ec4e                	sd	s3,24(sp)
    8000101c:	e852                	sd	s4,16(sp)
    8000101e:	e456                	sd	s5,8(sp)
    80001020:	e05a                	sd	s6,0(sp)
    80001022:	0080                	addi	s0,sp,64
    80001024:	84aa                	mv	s1,a0
    80001026:	89ae                	mv	s3,a1
    80001028:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    8000102a:	57fd                	li	a5,-1
    8000102c:	83e9                	srli	a5,a5,0x1a
    8000102e:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80001030:	4b31                	li	s6,12
  if(va >= MAXVA)
    80001032:	04b7f263          	bgeu	a5,a1,80001076 <walk+0x66>
    panic("walk");
    80001036:	00007517          	auipc	a0,0x7
    8000103a:	07a50513          	addi	a0,a0,122 # 800080b0 <etext+0xb0>
    8000103e:	fffff097          	auipc	ra,0xfffff
    80001042:	522080e7          	jalr	1314(ra) # 80000560 <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    80001046:	060a8663          	beqz	s5,800010b2 <walk+0xa2>
    8000104a:	00000097          	auipc	ra,0x0
    8000104e:	afe080e7          	jalr	-1282(ra) # 80000b48 <kalloc>
    80001052:	84aa                	mv	s1,a0
    80001054:	c529                	beqz	a0,8000109e <walk+0x8e>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80001056:	6605                	lui	a2,0x1
    80001058:	4581                	li	a1,0
    8000105a:	00000097          	auipc	ra,0x0
    8000105e:	cda080e7          	jalr	-806(ra) # 80000d34 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80001062:	00c4d793          	srli	a5,s1,0xc
    80001066:	07aa                	slli	a5,a5,0xa
    80001068:	0017e793          	ori	a5,a5,1
    8000106c:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    80001070:	3a5d                	addiw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7ffd7467>
    80001072:	036a0063          	beq	s4,s6,80001092 <walk+0x82>
    pte_t *pte = &pagetable[PX(level, va)];
    80001076:	0149d933          	srl	s2,s3,s4
    8000107a:	1ff97913          	andi	s2,s2,511
    8000107e:	090e                	slli	s2,s2,0x3
    80001080:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    80001082:	00093483          	ld	s1,0(s2)
    80001086:	0014f793          	andi	a5,s1,1
    8000108a:	dfd5                	beqz	a5,80001046 <walk+0x36>
      pagetable = (pagetable_t)PTE2PA(*pte);
    8000108c:	80a9                	srli	s1,s1,0xa
    8000108e:	04b2                	slli	s1,s1,0xc
    80001090:	b7c5                	j	80001070 <walk+0x60>
    }
  }
  return &pagetable[PX(0, va)];
    80001092:	00c9d513          	srli	a0,s3,0xc
    80001096:	1ff57513          	andi	a0,a0,511
    8000109a:	050e                	slli	a0,a0,0x3
    8000109c:	9526                	add	a0,a0,s1
}
    8000109e:	70e2                	ld	ra,56(sp)
    800010a0:	7442                	ld	s0,48(sp)
    800010a2:	74a2                	ld	s1,40(sp)
    800010a4:	7902                	ld	s2,32(sp)
    800010a6:	69e2                	ld	s3,24(sp)
    800010a8:	6a42                	ld	s4,16(sp)
    800010aa:	6aa2                	ld	s5,8(sp)
    800010ac:	6b02                	ld	s6,0(sp)
    800010ae:	6121                	addi	sp,sp,64
    800010b0:	8082                	ret
        return 0;
    800010b2:	4501                	li	a0,0
    800010b4:	b7ed                	j	8000109e <walk+0x8e>

00000000800010b6 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    800010b6:	57fd                	li	a5,-1
    800010b8:	83e9                	srli	a5,a5,0x1a
    800010ba:	00b7f463          	bgeu	a5,a1,800010c2 <walkaddr+0xc>
    return 0;
    800010be:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    800010c0:	8082                	ret
{
    800010c2:	1141                	addi	sp,sp,-16
    800010c4:	e406                	sd	ra,8(sp)
    800010c6:	e022                	sd	s0,0(sp)
    800010c8:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    800010ca:	4601                	li	a2,0
    800010cc:	00000097          	auipc	ra,0x0
    800010d0:	f44080e7          	jalr	-188(ra) # 80001010 <walk>
  if(pte == 0)
    800010d4:	c105                	beqz	a0,800010f4 <walkaddr+0x3e>
  if((*pte & PTE_V) == 0)
    800010d6:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    800010d8:	0117f693          	andi	a3,a5,17
    800010dc:	4745                	li	a4,17
    return 0;
    800010de:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    800010e0:	00e68663          	beq	a3,a4,800010ec <walkaddr+0x36>
}
    800010e4:	60a2                	ld	ra,8(sp)
    800010e6:	6402                	ld	s0,0(sp)
    800010e8:	0141                	addi	sp,sp,16
    800010ea:	8082                	ret
  pa = PTE2PA(*pte);
    800010ec:	83a9                	srli	a5,a5,0xa
    800010ee:	00c79513          	slli	a0,a5,0xc
  return pa;
    800010f2:	bfcd                	j	800010e4 <walkaddr+0x2e>
    return 0;
    800010f4:	4501                	li	a0,0
    800010f6:	b7fd                	j	800010e4 <walkaddr+0x2e>

00000000800010f8 <mappages>:
// physical addresses starting at pa. va and size might not
// be page-aligned. Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    800010f8:	715d                	addi	sp,sp,-80
    800010fa:	e486                	sd	ra,72(sp)
    800010fc:	e0a2                	sd	s0,64(sp)
    800010fe:	fc26                	sd	s1,56(sp)
    80001100:	f84a                	sd	s2,48(sp)
    80001102:	f44e                	sd	s3,40(sp)
    80001104:	f052                	sd	s4,32(sp)
    80001106:	ec56                	sd	s5,24(sp)
    80001108:	e85a                	sd	s6,16(sp)
    8000110a:	e45e                	sd	s7,8(sp)
    8000110c:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if(size == 0)
    8000110e:	c639                	beqz	a2,8000115c <mappages+0x64>
    80001110:	8aaa                	mv	s5,a0
    80001112:	8b3a                	mv	s6,a4
    panic("mappages: size");
  
  a = PGROUNDDOWN(va);
    80001114:	777d                	lui	a4,0xfffff
    80001116:	00e5f7b3          	and	a5,a1,a4
  last = PGROUNDDOWN(va + size - 1);
    8000111a:	fff58993          	addi	s3,a1,-1
    8000111e:	99b2                	add	s3,s3,a2
    80001120:	00e9f9b3          	and	s3,s3,a4
  a = PGROUNDDOWN(va);
    80001124:	893e                	mv	s2,a5
    80001126:	40f68a33          	sub	s4,a3,a5
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    8000112a:	6b85                	lui	s7,0x1
    8000112c:	014904b3          	add	s1,s2,s4
    if((pte = walk(pagetable, a, 1)) == 0)
    80001130:	4605                	li	a2,1
    80001132:	85ca                	mv	a1,s2
    80001134:	8556                	mv	a0,s5
    80001136:	00000097          	auipc	ra,0x0
    8000113a:	eda080e7          	jalr	-294(ra) # 80001010 <walk>
    8000113e:	cd1d                	beqz	a0,8000117c <mappages+0x84>
    if(*pte & PTE_V)
    80001140:	611c                	ld	a5,0(a0)
    80001142:	8b85                	andi	a5,a5,1
    80001144:	e785                	bnez	a5,8000116c <mappages+0x74>
    *pte = PA2PTE(pa) | perm | PTE_V;
    80001146:	80b1                	srli	s1,s1,0xc
    80001148:	04aa                	slli	s1,s1,0xa
    8000114a:	0164e4b3          	or	s1,s1,s6
    8000114e:	0014e493          	ori	s1,s1,1
    80001152:	e104                	sd	s1,0(a0)
    if(a == last)
    80001154:	05390063          	beq	s2,s3,80001194 <mappages+0x9c>
    a += PGSIZE;
    80001158:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    8000115a:	bfc9                	j	8000112c <mappages+0x34>
    panic("mappages: size");
    8000115c:	00007517          	auipc	a0,0x7
    80001160:	f5c50513          	addi	a0,a0,-164 # 800080b8 <etext+0xb8>
    80001164:	fffff097          	auipc	ra,0xfffff
    80001168:	3fc080e7          	jalr	1020(ra) # 80000560 <panic>
      panic("mappages: remap");
    8000116c:	00007517          	auipc	a0,0x7
    80001170:	f5c50513          	addi	a0,a0,-164 # 800080c8 <etext+0xc8>
    80001174:	fffff097          	auipc	ra,0xfffff
    80001178:	3ec080e7          	jalr	1004(ra) # 80000560 <panic>
      return -1;
    8000117c:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    8000117e:	60a6                	ld	ra,72(sp)
    80001180:	6406                	ld	s0,64(sp)
    80001182:	74e2                	ld	s1,56(sp)
    80001184:	7942                	ld	s2,48(sp)
    80001186:	79a2                	ld	s3,40(sp)
    80001188:	7a02                	ld	s4,32(sp)
    8000118a:	6ae2                	ld	s5,24(sp)
    8000118c:	6b42                	ld	s6,16(sp)
    8000118e:	6ba2                	ld	s7,8(sp)
    80001190:	6161                	addi	sp,sp,80
    80001192:	8082                	ret
  return 0;
    80001194:	4501                	li	a0,0
    80001196:	b7e5                	j	8000117e <mappages+0x86>

0000000080001198 <kvmmap>:
{
    80001198:	1141                	addi	sp,sp,-16
    8000119a:	e406                	sd	ra,8(sp)
    8000119c:	e022                	sd	s0,0(sp)
    8000119e:	0800                	addi	s0,sp,16
    800011a0:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    800011a2:	86b2                	mv	a3,a2
    800011a4:	863e                	mv	a2,a5
    800011a6:	00000097          	auipc	ra,0x0
    800011aa:	f52080e7          	jalr	-174(ra) # 800010f8 <mappages>
    800011ae:	e509                	bnez	a0,800011b8 <kvmmap+0x20>
}
    800011b0:	60a2                	ld	ra,8(sp)
    800011b2:	6402                	ld	s0,0(sp)
    800011b4:	0141                	addi	sp,sp,16
    800011b6:	8082                	ret
    panic("kvmmap");
    800011b8:	00007517          	auipc	a0,0x7
    800011bc:	f2050513          	addi	a0,a0,-224 # 800080d8 <etext+0xd8>
    800011c0:	fffff097          	auipc	ra,0xfffff
    800011c4:	3a0080e7          	jalr	928(ra) # 80000560 <panic>

00000000800011c8 <kvmmake>:
{
    800011c8:	1101                	addi	sp,sp,-32
    800011ca:	ec06                	sd	ra,24(sp)
    800011cc:	e822                	sd	s0,16(sp)
    800011ce:	e426                	sd	s1,8(sp)
    800011d0:	e04a                	sd	s2,0(sp)
    800011d2:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    800011d4:	00000097          	auipc	ra,0x0
    800011d8:	974080e7          	jalr	-1676(ra) # 80000b48 <kalloc>
    800011dc:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    800011de:	6605                	lui	a2,0x1
    800011e0:	4581                	li	a1,0
    800011e2:	00000097          	auipc	ra,0x0
    800011e6:	b52080e7          	jalr	-1198(ra) # 80000d34 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800011ea:	4719                	li	a4,6
    800011ec:	6685                	lui	a3,0x1
    800011ee:	10000637          	lui	a2,0x10000
    800011f2:	100005b7          	lui	a1,0x10000
    800011f6:	8526                	mv	a0,s1
    800011f8:	00000097          	auipc	ra,0x0
    800011fc:	fa0080e7          	jalr	-96(ra) # 80001198 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    80001200:	4719                	li	a4,6
    80001202:	6685                	lui	a3,0x1
    80001204:	10001637          	lui	a2,0x10001
    80001208:	100015b7          	lui	a1,0x10001
    8000120c:	8526                	mv	a0,s1
    8000120e:	00000097          	auipc	ra,0x0
    80001212:	f8a080e7          	jalr	-118(ra) # 80001198 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x400000, PTE_R | PTE_W);
    80001216:	4719                	li	a4,6
    80001218:	004006b7          	lui	a3,0x400
    8000121c:	0c000637          	lui	a2,0xc000
    80001220:	0c0005b7          	lui	a1,0xc000
    80001224:	8526                	mv	a0,s1
    80001226:	00000097          	auipc	ra,0x0
    8000122a:	f72080e7          	jalr	-142(ra) # 80001198 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    8000122e:	00007917          	auipc	s2,0x7
    80001232:	dd290913          	addi	s2,s2,-558 # 80008000 <etext>
    80001236:	4729                	li	a4,10
    80001238:	80007697          	auipc	a3,0x80007
    8000123c:	dc868693          	addi	a3,a3,-568 # 8000 <_entry-0x7fff8000>
    80001240:	4605                	li	a2,1
    80001242:	067e                	slli	a2,a2,0x1f
    80001244:	85b2                	mv	a1,a2
    80001246:	8526                	mv	a0,s1
    80001248:	00000097          	auipc	ra,0x0
    8000124c:	f50080e7          	jalr	-176(ra) # 80001198 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    80001250:	46c5                	li	a3,17
    80001252:	06ee                	slli	a3,a3,0x1b
    80001254:	4719                	li	a4,6
    80001256:	412686b3          	sub	a3,a3,s2
    8000125a:	864a                	mv	a2,s2
    8000125c:	85ca                	mv	a1,s2
    8000125e:	8526                	mv	a0,s1
    80001260:	00000097          	auipc	ra,0x0
    80001264:	f38080e7          	jalr	-200(ra) # 80001198 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    80001268:	4729                	li	a4,10
    8000126a:	6685                	lui	a3,0x1
    8000126c:	00006617          	auipc	a2,0x6
    80001270:	d9460613          	addi	a2,a2,-620 # 80007000 <_trampoline>
    80001274:	040005b7          	lui	a1,0x4000
    80001278:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    8000127a:	05b2                	slli	a1,a1,0xc
    8000127c:	8526                	mv	a0,s1
    8000127e:	00000097          	auipc	ra,0x0
    80001282:	f1a080e7          	jalr	-230(ra) # 80001198 <kvmmap>
  proc_mapstacks(kpgtbl);
    80001286:	8526                	mv	a0,s1
    80001288:	00000097          	auipc	ra,0x0
    8000128c:	65c080e7          	jalr	1628(ra) # 800018e4 <proc_mapstacks>
}
    80001290:	8526                	mv	a0,s1
    80001292:	60e2                	ld	ra,24(sp)
    80001294:	6442                	ld	s0,16(sp)
    80001296:	64a2                	ld	s1,8(sp)
    80001298:	6902                	ld	s2,0(sp)
    8000129a:	6105                	addi	sp,sp,32
    8000129c:	8082                	ret

000000008000129e <kvminit>:
{
    8000129e:	1141                	addi	sp,sp,-16
    800012a0:	e406                	sd	ra,8(sp)
    800012a2:	e022                	sd	s0,0(sp)
    800012a4:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    800012a6:	00000097          	auipc	ra,0x0
    800012aa:	f22080e7          	jalr	-222(ra) # 800011c8 <kvmmake>
    800012ae:	0000a797          	auipc	a5,0xa
    800012b2:	24a7b923          	sd	a0,594(a5) # 8000b500 <kernel_pagetable>
}
    800012b6:	60a2                	ld	ra,8(sp)
    800012b8:	6402                	ld	s0,0(sp)
    800012ba:	0141                	addi	sp,sp,16
    800012bc:	8082                	ret

00000000800012be <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. The mappings must exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    800012be:	715d                	addi	sp,sp,-80
    800012c0:	e486                	sd	ra,72(sp)
    800012c2:	e0a2                	sd	s0,64(sp)
    800012c4:	0880                	addi	s0,sp,80
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    800012c6:	03459793          	slli	a5,a1,0x34
    800012ca:	e39d                	bnez	a5,800012f0 <uvmunmap+0x32>
    800012cc:	f84a                	sd	s2,48(sp)
    800012ce:	f44e                	sd	s3,40(sp)
    800012d0:	f052                	sd	s4,32(sp)
    800012d2:	ec56                	sd	s5,24(sp)
    800012d4:	e85a                	sd	s6,16(sp)
    800012d6:	e45e                	sd	s7,8(sp)
    800012d8:	8a2a                	mv	s4,a0
    800012da:	892e                	mv	s2,a1
    800012dc:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800012de:	0632                	slli	a2,a2,0xc
    800012e0:	00b609b3          	add	s3,a2,a1
    if((pte = walk(pagetable, a, 0)) == 0)
      panic("uvmunmap: walk");
    if((*pte & PTE_V) == 0)
      panic("uvmunmap: not mapped");
    if(PTE_FLAGS(*pte) == PTE_V)
    800012e4:	4b85                	li	s7,1
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800012e6:	6b05                	lui	s6,0x1
    800012e8:	0935fb63          	bgeu	a1,s3,8000137e <uvmunmap+0xc0>
    800012ec:	fc26                	sd	s1,56(sp)
    800012ee:	a8a9                	j	80001348 <uvmunmap+0x8a>
    800012f0:	fc26                	sd	s1,56(sp)
    800012f2:	f84a                	sd	s2,48(sp)
    800012f4:	f44e                	sd	s3,40(sp)
    800012f6:	f052                	sd	s4,32(sp)
    800012f8:	ec56                	sd	s5,24(sp)
    800012fa:	e85a                	sd	s6,16(sp)
    800012fc:	e45e                	sd	s7,8(sp)
    panic("uvmunmap: not aligned");
    800012fe:	00007517          	auipc	a0,0x7
    80001302:	de250513          	addi	a0,a0,-542 # 800080e0 <etext+0xe0>
    80001306:	fffff097          	auipc	ra,0xfffff
    8000130a:	25a080e7          	jalr	602(ra) # 80000560 <panic>
      panic("uvmunmap: walk");
    8000130e:	00007517          	auipc	a0,0x7
    80001312:	dea50513          	addi	a0,a0,-534 # 800080f8 <etext+0xf8>
    80001316:	fffff097          	auipc	ra,0xfffff
    8000131a:	24a080e7          	jalr	586(ra) # 80000560 <panic>
      panic("uvmunmap: not mapped");
    8000131e:	00007517          	auipc	a0,0x7
    80001322:	dea50513          	addi	a0,a0,-534 # 80008108 <etext+0x108>
    80001326:	fffff097          	auipc	ra,0xfffff
    8000132a:	23a080e7          	jalr	570(ra) # 80000560 <panic>
      panic("uvmunmap: not a leaf");
    8000132e:	00007517          	auipc	a0,0x7
    80001332:	df250513          	addi	a0,a0,-526 # 80008120 <etext+0x120>
    80001336:	fffff097          	auipc	ra,0xfffff
    8000133a:	22a080e7          	jalr	554(ra) # 80000560 <panic>
    if(do_free){
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
    8000133e:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001342:	995a                	add	s2,s2,s6
    80001344:	03397c63          	bgeu	s2,s3,8000137c <uvmunmap+0xbe>
    if((pte = walk(pagetable, a, 0)) == 0)
    80001348:	4601                	li	a2,0
    8000134a:	85ca                	mv	a1,s2
    8000134c:	8552                	mv	a0,s4
    8000134e:	00000097          	auipc	ra,0x0
    80001352:	cc2080e7          	jalr	-830(ra) # 80001010 <walk>
    80001356:	84aa                	mv	s1,a0
    80001358:	d95d                	beqz	a0,8000130e <uvmunmap+0x50>
    if((*pte & PTE_V) == 0)
    8000135a:	6108                	ld	a0,0(a0)
    8000135c:	00157793          	andi	a5,a0,1
    80001360:	dfdd                	beqz	a5,8000131e <uvmunmap+0x60>
    if(PTE_FLAGS(*pte) == PTE_V)
    80001362:	3ff57793          	andi	a5,a0,1023
    80001366:	fd7784e3          	beq	a5,s7,8000132e <uvmunmap+0x70>
    if(do_free){
    8000136a:	fc0a8ae3          	beqz	s5,8000133e <uvmunmap+0x80>
      uint64 pa = PTE2PA(*pte);
    8000136e:	8129                	srli	a0,a0,0xa
      kfree((void*)pa);
    80001370:	0532                	slli	a0,a0,0xc
    80001372:	fffff097          	auipc	ra,0xfffff
    80001376:	6d8080e7          	jalr	1752(ra) # 80000a4a <kfree>
    8000137a:	b7d1                	j	8000133e <uvmunmap+0x80>
    8000137c:	74e2                	ld	s1,56(sp)
    8000137e:	7942                	ld	s2,48(sp)
    80001380:	79a2                	ld	s3,40(sp)
    80001382:	7a02                	ld	s4,32(sp)
    80001384:	6ae2                	ld	s5,24(sp)
    80001386:	6b42                	ld	s6,16(sp)
    80001388:	6ba2                	ld	s7,8(sp)
  }
}
    8000138a:	60a6                	ld	ra,72(sp)
    8000138c:	6406                	ld	s0,64(sp)
    8000138e:	6161                	addi	sp,sp,80
    80001390:	8082                	ret

0000000080001392 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80001392:	1101                	addi	sp,sp,-32
    80001394:	ec06                	sd	ra,24(sp)
    80001396:	e822                	sd	s0,16(sp)
    80001398:	e426                	sd	s1,8(sp)
    8000139a:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    8000139c:	fffff097          	auipc	ra,0xfffff
    800013a0:	7ac080e7          	jalr	1964(ra) # 80000b48 <kalloc>
    800013a4:	84aa                	mv	s1,a0
  if(pagetable == 0)
    800013a6:	c519                	beqz	a0,800013b4 <uvmcreate+0x22>
    return 0;
  memset(pagetable, 0, PGSIZE);
    800013a8:	6605                	lui	a2,0x1
    800013aa:	4581                	li	a1,0
    800013ac:	00000097          	auipc	ra,0x0
    800013b0:	988080e7          	jalr	-1656(ra) # 80000d34 <memset>
  return pagetable;
}
    800013b4:	8526                	mv	a0,s1
    800013b6:	60e2                	ld	ra,24(sp)
    800013b8:	6442                	ld	s0,16(sp)
    800013ba:	64a2                	ld	s1,8(sp)
    800013bc:	6105                	addi	sp,sp,32
    800013be:	8082                	ret

00000000800013c0 <uvmfirst>:
// Load the user initcode into address 0 of pagetable,
// for the very first process.
// sz must be less than a page.
void
uvmfirst(pagetable_t pagetable, uchar *src, uint sz)
{
    800013c0:	7179                	addi	sp,sp,-48
    800013c2:	f406                	sd	ra,40(sp)
    800013c4:	f022                	sd	s0,32(sp)
    800013c6:	ec26                	sd	s1,24(sp)
    800013c8:	e84a                	sd	s2,16(sp)
    800013ca:	e44e                	sd	s3,8(sp)
    800013cc:	e052                	sd	s4,0(sp)
    800013ce:	1800                	addi	s0,sp,48
  char *mem;

  if(sz >= PGSIZE)
    800013d0:	6785                	lui	a5,0x1
    800013d2:	04f67863          	bgeu	a2,a5,80001422 <uvmfirst+0x62>
    800013d6:	8a2a                	mv	s4,a0
    800013d8:	89ae                	mv	s3,a1
    800013da:	84b2                	mv	s1,a2
    panic("uvmfirst: more than a page");
  mem = kalloc();
    800013dc:	fffff097          	auipc	ra,0xfffff
    800013e0:	76c080e7          	jalr	1900(ra) # 80000b48 <kalloc>
    800013e4:	892a                	mv	s2,a0
  memset(mem, 0, PGSIZE);
    800013e6:	6605                	lui	a2,0x1
    800013e8:	4581                	li	a1,0
    800013ea:	00000097          	auipc	ra,0x0
    800013ee:	94a080e7          	jalr	-1718(ra) # 80000d34 <memset>
  mappages(pagetable, 0, PGSIZE, (uint64)mem, PTE_W|PTE_R|PTE_X|PTE_U);
    800013f2:	4779                	li	a4,30
    800013f4:	86ca                	mv	a3,s2
    800013f6:	6605                	lui	a2,0x1
    800013f8:	4581                	li	a1,0
    800013fa:	8552                	mv	a0,s4
    800013fc:	00000097          	auipc	ra,0x0
    80001400:	cfc080e7          	jalr	-772(ra) # 800010f8 <mappages>
  memmove(mem, src, sz);
    80001404:	8626                	mv	a2,s1
    80001406:	85ce                	mv	a1,s3
    80001408:	854a                	mv	a0,s2
    8000140a:	00000097          	auipc	ra,0x0
    8000140e:	986080e7          	jalr	-1658(ra) # 80000d90 <memmove>
}
    80001412:	70a2                	ld	ra,40(sp)
    80001414:	7402                	ld	s0,32(sp)
    80001416:	64e2                	ld	s1,24(sp)
    80001418:	6942                	ld	s2,16(sp)
    8000141a:	69a2                	ld	s3,8(sp)
    8000141c:	6a02                	ld	s4,0(sp)
    8000141e:	6145                	addi	sp,sp,48
    80001420:	8082                	ret
    panic("uvmfirst: more than a page");
    80001422:	00007517          	auipc	a0,0x7
    80001426:	d1650513          	addi	a0,a0,-746 # 80008138 <etext+0x138>
    8000142a:	fffff097          	auipc	ra,0xfffff
    8000142e:	136080e7          	jalr	310(ra) # 80000560 <panic>

0000000080001432 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    80001432:	1101                	addi	sp,sp,-32
    80001434:	ec06                	sd	ra,24(sp)
    80001436:	e822                	sd	s0,16(sp)
    80001438:	e426                	sd	s1,8(sp)
    8000143a:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    8000143c:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    8000143e:	00b67d63          	bgeu	a2,a1,80001458 <uvmdealloc+0x26>
    80001442:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    80001444:	6785                	lui	a5,0x1
    80001446:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001448:	00f60733          	add	a4,a2,a5
    8000144c:	76fd                	lui	a3,0xfffff
    8000144e:	8f75                	and	a4,a4,a3
    80001450:	97ae                	add	a5,a5,a1
    80001452:	8ff5                	and	a5,a5,a3
    80001454:	00f76863          	bltu	a4,a5,80001464 <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    80001458:	8526                	mv	a0,s1
    8000145a:	60e2                	ld	ra,24(sp)
    8000145c:	6442                	ld	s0,16(sp)
    8000145e:	64a2                	ld	s1,8(sp)
    80001460:	6105                	addi	sp,sp,32
    80001462:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    80001464:	8f99                	sub	a5,a5,a4
    80001466:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    80001468:	4685                	li	a3,1
    8000146a:	0007861b          	sext.w	a2,a5
    8000146e:	85ba                	mv	a1,a4
    80001470:	00000097          	auipc	ra,0x0
    80001474:	e4e080e7          	jalr	-434(ra) # 800012be <uvmunmap>
    80001478:	b7c5                	j	80001458 <uvmdealloc+0x26>

000000008000147a <uvmalloc>:
  if(newsz < oldsz)
    8000147a:	0ab66b63          	bltu	a2,a1,80001530 <uvmalloc+0xb6>
{
    8000147e:	7139                	addi	sp,sp,-64
    80001480:	fc06                	sd	ra,56(sp)
    80001482:	f822                	sd	s0,48(sp)
    80001484:	ec4e                	sd	s3,24(sp)
    80001486:	e852                	sd	s4,16(sp)
    80001488:	e456                	sd	s5,8(sp)
    8000148a:	0080                	addi	s0,sp,64
    8000148c:	8aaa                	mv	s5,a0
    8000148e:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    80001490:	6785                	lui	a5,0x1
    80001492:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001494:	95be                	add	a1,a1,a5
    80001496:	77fd                	lui	a5,0xfffff
    80001498:	00f5f9b3          	and	s3,a1,a5
  for(a = oldsz; a < newsz; a += PGSIZE){
    8000149c:	08c9fc63          	bgeu	s3,a2,80001534 <uvmalloc+0xba>
    800014a0:	f426                	sd	s1,40(sp)
    800014a2:	f04a                	sd	s2,32(sp)
    800014a4:	e05a                	sd	s6,0(sp)
    800014a6:	894e                	mv	s2,s3
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    800014a8:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    800014ac:	fffff097          	auipc	ra,0xfffff
    800014b0:	69c080e7          	jalr	1692(ra) # 80000b48 <kalloc>
    800014b4:	84aa                	mv	s1,a0
    if(mem == 0){
    800014b6:	c915                	beqz	a0,800014ea <uvmalloc+0x70>
    memset(mem, 0, PGSIZE);
    800014b8:	6605                	lui	a2,0x1
    800014ba:	4581                	li	a1,0
    800014bc:	00000097          	auipc	ra,0x0
    800014c0:	878080e7          	jalr	-1928(ra) # 80000d34 <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    800014c4:	875a                	mv	a4,s6
    800014c6:	86a6                	mv	a3,s1
    800014c8:	6605                	lui	a2,0x1
    800014ca:	85ca                	mv	a1,s2
    800014cc:	8556                	mv	a0,s5
    800014ce:	00000097          	auipc	ra,0x0
    800014d2:	c2a080e7          	jalr	-982(ra) # 800010f8 <mappages>
    800014d6:	ed05                	bnez	a0,8000150e <uvmalloc+0x94>
  for(a = oldsz; a < newsz; a += PGSIZE){
    800014d8:	6785                	lui	a5,0x1
    800014da:	993e                	add	s2,s2,a5
    800014dc:	fd4968e3          	bltu	s2,s4,800014ac <uvmalloc+0x32>
  return newsz;
    800014e0:	8552                	mv	a0,s4
    800014e2:	74a2                	ld	s1,40(sp)
    800014e4:	7902                	ld	s2,32(sp)
    800014e6:	6b02                	ld	s6,0(sp)
    800014e8:	a821                	j	80001500 <uvmalloc+0x86>
      uvmdealloc(pagetable, a, oldsz);
    800014ea:	864e                	mv	a2,s3
    800014ec:	85ca                	mv	a1,s2
    800014ee:	8556                	mv	a0,s5
    800014f0:	00000097          	auipc	ra,0x0
    800014f4:	f42080e7          	jalr	-190(ra) # 80001432 <uvmdealloc>
      return 0;
    800014f8:	4501                	li	a0,0
    800014fa:	74a2                	ld	s1,40(sp)
    800014fc:	7902                	ld	s2,32(sp)
    800014fe:	6b02                	ld	s6,0(sp)
}
    80001500:	70e2                	ld	ra,56(sp)
    80001502:	7442                	ld	s0,48(sp)
    80001504:	69e2                	ld	s3,24(sp)
    80001506:	6a42                	ld	s4,16(sp)
    80001508:	6aa2                	ld	s5,8(sp)
    8000150a:	6121                	addi	sp,sp,64
    8000150c:	8082                	ret
      kfree(mem);
    8000150e:	8526                	mv	a0,s1
    80001510:	fffff097          	auipc	ra,0xfffff
    80001514:	53a080e7          	jalr	1338(ra) # 80000a4a <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001518:	864e                	mv	a2,s3
    8000151a:	85ca                	mv	a1,s2
    8000151c:	8556                	mv	a0,s5
    8000151e:	00000097          	auipc	ra,0x0
    80001522:	f14080e7          	jalr	-236(ra) # 80001432 <uvmdealloc>
      return 0;
    80001526:	4501                	li	a0,0
    80001528:	74a2                	ld	s1,40(sp)
    8000152a:	7902                	ld	s2,32(sp)
    8000152c:	6b02                	ld	s6,0(sp)
    8000152e:	bfc9                	j	80001500 <uvmalloc+0x86>
    return oldsz;
    80001530:	852e                	mv	a0,a1
}
    80001532:	8082                	ret
  return newsz;
    80001534:	8532                	mv	a0,a2
    80001536:	b7e9                	j	80001500 <uvmalloc+0x86>

0000000080001538 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    80001538:	7179                	addi	sp,sp,-48
    8000153a:	f406                	sd	ra,40(sp)
    8000153c:	f022                	sd	s0,32(sp)
    8000153e:	ec26                	sd	s1,24(sp)
    80001540:	e84a                	sd	s2,16(sp)
    80001542:	e44e                	sd	s3,8(sp)
    80001544:	e052                	sd	s4,0(sp)
    80001546:	1800                	addi	s0,sp,48
    80001548:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    8000154a:	84aa                	mv	s1,a0
    8000154c:	6905                	lui	s2,0x1
    8000154e:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    80001550:	4985                	li	s3,1
    80001552:	a829                	j	8000156c <freewalk+0x34>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    80001554:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    80001556:	00c79513          	slli	a0,a5,0xc
    8000155a:	00000097          	auipc	ra,0x0
    8000155e:	fde080e7          	jalr	-34(ra) # 80001538 <freewalk>
      pagetable[i] = 0;
    80001562:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    80001566:	04a1                	addi	s1,s1,8
    80001568:	03248163          	beq	s1,s2,8000158a <freewalk+0x52>
    pte_t pte = pagetable[i];
    8000156c:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    8000156e:	00f7f713          	andi	a4,a5,15
    80001572:	ff3701e3          	beq	a4,s3,80001554 <freewalk+0x1c>
    } else if(pte & PTE_V){
    80001576:	8b85                	andi	a5,a5,1
    80001578:	d7fd                	beqz	a5,80001566 <freewalk+0x2e>
      panic("freewalk: leaf");
    8000157a:	00007517          	auipc	a0,0x7
    8000157e:	bde50513          	addi	a0,a0,-1058 # 80008158 <etext+0x158>
    80001582:	fffff097          	auipc	ra,0xfffff
    80001586:	fde080e7          	jalr	-34(ra) # 80000560 <panic>
    }
  }
  kfree((void*)pagetable);
    8000158a:	8552                	mv	a0,s4
    8000158c:	fffff097          	auipc	ra,0xfffff
    80001590:	4be080e7          	jalr	1214(ra) # 80000a4a <kfree>
}
    80001594:	70a2                	ld	ra,40(sp)
    80001596:	7402                	ld	s0,32(sp)
    80001598:	64e2                	ld	s1,24(sp)
    8000159a:	6942                	ld	s2,16(sp)
    8000159c:	69a2                	ld	s3,8(sp)
    8000159e:	6a02                	ld	s4,0(sp)
    800015a0:	6145                	addi	sp,sp,48
    800015a2:	8082                	ret

00000000800015a4 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    800015a4:	1101                	addi	sp,sp,-32
    800015a6:	ec06                	sd	ra,24(sp)
    800015a8:	e822                	sd	s0,16(sp)
    800015aa:	e426                	sd	s1,8(sp)
    800015ac:	1000                	addi	s0,sp,32
    800015ae:	84aa                	mv	s1,a0
  if(sz > 0)
    800015b0:	e999                	bnez	a1,800015c6 <uvmfree+0x22>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    800015b2:	8526                	mv	a0,s1
    800015b4:	00000097          	auipc	ra,0x0
    800015b8:	f84080e7          	jalr	-124(ra) # 80001538 <freewalk>
}
    800015bc:	60e2                	ld	ra,24(sp)
    800015be:	6442                	ld	s0,16(sp)
    800015c0:	64a2                	ld	s1,8(sp)
    800015c2:	6105                	addi	sp,sp,32
    800015c4:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    800015c6:	6785                	lui	a5,0x1
    800015c8:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800015ca:	95be                	add	a1,a1,a5
    800015cc:	4685                	li	a3,1
    800015ce:	00c5d613          	srli	a2,a1,0xc
    800015d2:	4581                	li	a1,0
    800015d4:	00000097          	auipc	ra,0x0
    800015d8:	cea080e7          	jalr	-790(ra) # 800012be <uvmunmap>
    800015dc:	bfd9                	j	800015b2 <uvmfree+0xe>

00000000800015de <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    800015de:	c679                	beqz	a2,800016ac <uvmcopy+0xce>
{
    800015e0:	715d                	addi	sp,sp,-80
    800015e2:	e486                	sd	ra,72(sp)
    800015e4:	e0a2                	sd	s0,64(sp)
    800015e6:	fc26                	sd	s1,56(sp)
    800015e8:	f84a                	sd	s2,48(sp)
    800015ea:	f44e                	sd	s3,40(sp)
    800015ec:	f052                	sd	s4,32(sp)
    800015ee:	ec56                	sd	s5,24(sp)
    800015f0:	e85a                	sd	s6,16(sp)
    800015f2:	e45e                	sd	s7,8(sp)
    800015f4:	0880                	addi	s0,sp,80
    800015f6:	8b2a                	mv	s6,a0
    800015f8:	8aae                	mv	s5,a1
    800015fa:	8a32                	mv	s4,a2
  for(i = 0; i < sz; i += PGSIZE){
    800015fc:	4981                	li	s3,0
    if((pte = walk(old, i, 0)) == 0)
    800015fe:	4601                	li	a2,0
    80001600:	85ce                	mv	a1,s3
    80001602:	855a                	mv	a0,s6
    80001604:	00000097          	auipc	ra,0x0
    80001608:	a0c080e7          	jalr	-1524(ra) # 80001010 <walk>
    8000160c:	c531                	beqz	a0,80001658 <uvmcopy+0x7a>
      panic("uvmcopy: pte should exist");
    if((*pte & PTE_V) == 0)
    8000160e:	6118                	ld	a4,0(a0)
    80001610:	00177793          	andi	a5,a4,1
    80001614:	cbb1                	beqz	a5,80001668 <uvmcopy+0x8a>
      panic("uvmcopy: page not present");
    pa = PTE2PA(*pte);
    80001616:	00a75593          	srli	a1,a4,0xa
    8000161a:	00c59b93          	slli	s7,a1,0xc
    flags = PTE_FLAGS(*pte);
    8000161e:	3ff77493          	andi	s1,a4,1023
    if((mem = kalloc()) == 0)
    80001622:	fffff097          	auipc	ra,0xfffff
    80001626:	526080e7          	jalr	1318(ra) # 80000b48 <kalloc>
    8000162a:	892a                	mv	s2,a0
    8000162c:	c939                	beqz	a0,80001682 <uvmcopy+0xa4>
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    8000162e:	6605                	lui	a2,0x1
    80001630:	85de                	mv	a1,s7
    80001632:	fffff097          	auipc	ra,0xfffff
    80001636:	75e080e7          	jalr	1886(ra) # 80000d90 <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    8000163a:	8726                	mv	a4,s1
    8000163c:	86ca                	mv	a3,s2
    8000163e:	6605                	lui	a2,0x1
    80001640:	85ce                	mv	a1,s3
    80001642:	8556                	mv	a0,s5
    80001644:	00000097          	auipc	ra,0x0
    80001648:	ab4080e7          	jalr	-1356(ra) # 800010f8 <mappages>
    8000164c:	e515                	bnez	a0,80001678 <uvmcopy+0x9a>
  for(i = 0; i < sz; i += PGSIZE){
    8000164e:	6785                	lui	a5,0x1
    80001650:	99be                	add	s3,s3,a5
    80001652:	fb49e6e3          	bltu	s3,s4,800015fe <uvmcopy+0x20>
    80001656:	a081                	j	80001696 <uvmcopy+0xb8>
      panic("uvmcopy: pte should exist");
    80001658:	00007517          	auipc	a0,0x7
    8000165c:	b1050513          	addi	a0,a0,-1264 # 80008168 <etext+0x168>
    80001660:	fffff097          	auipc	ra,0xfffff
    80001664:	f00080e7          	jalr	-256(ra) # 80000560 <panic>
      panic("uvmcopy: page not present");
    80001668:	00007517          	auipc	a0,0x7
    8000166c:	b2050513          	addi	a0,a0,-1248 # 80008188 <etext+0x188>
    80001670:	fffff097          	auipc	ra,0xfffff
    80001674:	ef0080e7          	jalr	-272(ra) # 80000560 <panic>
      kfree(mem);
    80001678:	854a                	mv	a0,s2
    8000167a:	fffff097          	auipc	ra,0xfffff
    8000167e:	3d0080e7          	jalr	976(ra) # 80000a4a <kfree>
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    80001682:	4685                	li	a3,1
    80001684:	00c9d613          	srli	a2,s3,0xc
    80001688:	4581                	li	a1,0
    8000168a:	8556                	mv	a0,s5
    8000168c:	00000097          	auipc	ra,0x0
    80001690:	c32080e7          	jalr	-974(ra) # 800012be <uvmunmap>
  return -1;
    80001694:	557d                	li	a0,-1
}
    80001696:	60a6                	ld	ra,72(sp)
    80001698:	6406                	ld	s0,64(sp)
    8000169a:	74e2                	ld	s1,56(sp)
    8000169c:	7942                	ld	s2,48(sp)
    8000169e:	79a2                	ld	s3,40(sp)
    800016a0:	7a02                	ld	s4,32(sp)
    800016a2:	6ae2                	ld	s5,24(sp)
    800016a4:	6b42                	ld	s6,16(sp)
    800016a6:	6ba2                	ld	s7,8(sp)
    800016a8:	6161                	addi	sp,sp,80
    800016aa:	8082                	ret
  return 0;
    800016ac:	4501                	li	a0,0
}
    800016ae:	8082                	ret

00000000800016b0 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800016b0:	1141                	addi	sp,sp,-16
    800016b2:	e406                	sd	ra,8(sp)
    800016b4:	e022                	sd	s0,0(sp)
    800016b6:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    800016b8:	4601                	li	a2,0
    800016ba:	00000097          	auipc	ra,0x0
    800016be:	956080e7          	jalr	-1706(ra) # 80001010 <walk>
  if(pte == 0)
    800016c2:	c901                	beqz	a0,800016d2 <uvmclear+0x22>
    panic("uvmclear");
  *pte &= ~PTE_U;
    800016c4:	611c                	ld	a5,0(a0)
    800016c6:	9bbd                	andi	a5,a5,-17
    800016c8:	e11c                	sd	a5,0(a0)
}
    800016ca:	60a2                	ld	ra,8(sp)
    800016cc:	6402                	ld	s0,0(sp)
    800016ce:	0141                	addi	sp,sp,16
    800016d0:	8082                	ret
    panic("uvmclear");
    800016d2:	00007517          	auipc	a0,0x7
    800016d6:	ad650513          	addi	a0,a0,-1322 # 800081a8 <etext+0x1a8>
    800016da:	fffff097          	auipc	ra,0xfffff
    800016de:	e86080e7          	jalr	-378(ra) # 80000560 <panic>

00000000800016e2 <copyout>:
int
copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    800016e2:	c6bd                	beqz	a3,80001750 <copyout+0x6e>
{
    800016e4:	715d                	addi	sp,sp,-80
    800016e6:	e486                	sd	ra,72(sp)
    800016e8:	e0a2                	sd	s0,64(sp)
    800016ea:	fc26                	sd	s1,56(sp)
    800016ec:	f84a                	sd	s2,48(sp)
    800016ee:	f44e                	sd	s3,40(sp)
    800016f0:	f052                	sd	s4,32(sp)
    800016f2:	ec56                	sd	s5,24(sp)
    800016f4:	e85a                	sd	s6,16(sp)
    800016f6:	e45e                	sd	s7,8(sp)
    800016f8:	e062                	sd	s8,0(sp)
    800016fa:	0880                	addi	s0,sp,80
    800016fc:	8b2a                	mv	s6,a0
    800016fe:	8c2e                	mv	s8,a1
    80001700:	8a32                	mv	s4,a2
    80001702:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(dstva);
    80001704:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (dstva - va0);
    80001706:	6a85                	lui	s5,0x1
    80001708:	a015                	j	8000172c <copyout+0x4a>
    if(n > len)
      n = len;
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    8000170a:	9562                	add	a0,a0,s8
    8000170c:	0004861b          	sext.w	a2,s1
    80001710:	85d2                	mv	a1,s4
    80001712:	41250533          	sub	a0,a0,s2
    80001716:	fffff097          	auipc	ra,0xfffff
    8000171a:	67a080e7          	jalr	1658(ra) # 80000d90 <memmove>

    len -= n;
    8000171e:	409989b3          	sub	s3,s3,s1
    src += n;
    80001722:	9a26                	add	s4,s4,s1
    dstva = va0 + PGSIZE;
    80001724:	01590c33          	add	s8,s2,s5
  while(len > 0){
    80001728:	02098263          	beqz	s3,8000174c <copyout+0x6a>
    va0 = PGROUNDDOWN(dstva);
    8000172c:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    80001730:	85ca                	mv	a1,s2
    80001732:	855a                	mv	a0,s6
    80001734:	00000097          	auipc	ra,0x0
    80001738:	982080e7          	jalr	-1662(ra) # 800010b6 <walkaddr>
    if(pa0 == 0)
    8000173c:	cd01                	beqz	a0,80001754 <copyout+0x72>
    n = PGSIZE - (dstva - va0);
    8000173e:	418904b3          	sub	s1,s2,s8
    80001742:	94d6                	add	s1,s1,s5
    if(n > len)
    80001744:	fc99f3e3          	bgeu	s3,s1,8000170a <copyout+0x28>
    80001748:	84ce                	mv	s1,s3
    8000174a:	b7c1                	j	8000170a <copyout+0x28>
  }
  return 0;
    8000174c:	4501                	li	a0,0
    8000174e:	a021                	j	80001756 <copyout+0x74>
    80001750:	4501                	li	a0,0
}
    80001752:	8082                	ret
      return -1;
    80001754:	557d                	li	a0,-1
}
    80001756:	60a6                	ld	ra,72(sp)
    80001758:	6406                	ld	s0,64(sp)
    8000175a:	74e2                	ld	s1,56(sp)
    8000175c:	7942                	ld	s2,48(sp)
    8000175e:	79a2                	ld	s3,40(sp)
    80001760:	7a02                	ld	s4,32(sp)
    80001762:	6ae2                	ld	s5,24(sp)
    80001764:	6b42                	ld	s6,16(sp)
    80001766:	6ba2                	ld	s7,8(sp)
    80001768:	6c02                	ld	s8,0(sp)
    8000176a:	6161                	addi	sp,sp,80
    8000176c:	8082                	ret

000000008000176e <copyin>:
int
copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    8000176e:	caa5                	beqz	a3,800017de <copyin+0x70>
{
    80001770:	715d                	addi	sp,sp,-80
    80001772:	e486                	sd	ra,72(sp)
    80001774:	e0a2                	sd	s0,64(sp)
    80001776:	fc26                	sd	s1,56(sp)
    80001778:	f84a                	sd	s2,48(sp)
    8000177a:	f44e                	sd	s3,40(sp)
    8000177c:	f052                	sd	s4,32(sp)
    8000177e:	ec56                	sd	s5,24(sp)
    80001780:	e85a                	sd	s6,16(sp)
    80001782:	e45e                	sd	s7,8(sp)
    80001784:	e062                	sd	s8,0(sp)
    80001786:	0880                	addi	s0,sp,80
    80001788:	8b2a                	mv	s6,a0
    8000178a:	8a2e                	mv	s4,a1
    8000178c:	8c32                	mv	s8,a2
    8000178e:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(srcva);
    80001790:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    80001792:	6a85                	lui	s5,0x1
    80001794:	a01d                	j	800017ba <copyin+0x4c>
    if(n > len)
      n = len;
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80001796:	018505b3          	add	a1,a0,s8
    8000179a:	0004861b          	sext.w	a2,s1
    8000179e:	412585b3          	sub	a1,a1,s2
    800017a2:	8552                	mv	a0,s4
    800017a4:	fffff097          	auipc	ra,0xfffff
    800017a8:	5ec080e7          	jalr	1516(ra) # 80000d90 <memmove>

    len -= n;
    800017ac:	409989b3          	sub	s3,s3,s1
    dst += n;
    800017b0:	9a26                	add	s4,s4,s1
    srcva = va0 + PGSIZE;
    800017b2:	01590c33          	add	s8,s2,s5
  while(len > 0){
    800017b6:	02098263          	beqz	s3,800017da <copyin+0x6c>
    va0 = PGROUNDDOWN(srcva);
    800017ba:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    800017be:	85ca                	mv	a1,s2
    800017c0:	855a                	mv	a0,s6
    800017c2:	00000097          	auipc	ra,0x0
    800017c6:	8f4080e7          	jalr	-1804(ra) # 800010b6 <walkaddr>
    if(pa0 == 0)
    800017ca:	cd01                	beqz	a0,800017e2 <copyin+0x74>
    n = PGSIZE - (srcva - va0);
    800017cc:	418904b3          	sub	s1,s2,s8
    800017d0:	94d6                	add	s1,s1,s5
    if(n > len)
    800017d2:	fc99f2e3          	bgeu	s3,s1,80001796 <copyin+0x28>
    800017d6:	84ce                	mv	s1,s3
    800017d8:	bf7d                	j	80001796 <copyin+0x28>
  }
  return 0;
    800017da:	4501                	li	a0,0
    800017dc:	a021                	j	800017e4 <copyin+0x76>
    800017de:	4501                	li	a0,0
}
    800017e0:	8082                	ret
      return -1;
    800017e2:	557d                	li	a0,-1
}
    800017e4:	60a6                	ld	ra,72(sp)
    800017e6:	6406                	ld	s0,64(sp)
    800017e8:	74e2                	ld	s1,56(sp)
    800017ea:	7942                	ld	s2,48(sp)
    800017ec:	79a2                	ld	s3,40(sp)
    800017ee:	7a02                	ld	s4,32(sp)
    800017f0:	6ae2                	ld	s5,24(sp)
    800017f2:	6b42                	ld	s6,16(sp)
    800017f4:	6ba2                	ld	s7,8(sp)
    800017f6:	6c02                	ld	s8,0(sp)
    800017f8:	6161                	addi	sp,sp,80
    800017fa:	8082                	ret

00000000800017fc <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    800017fc:	cacd                	beqz	a3,800018ae <copyinstr+0xb2>
{
    800017fe:	715d                	addi	sp,sp,-80
    80001800:	e486                	sd	ra,72(sp)
    80001802:	e0a2                	sd	s0,64(sp)
    80001804:	fc26                	sd	s1,56(sp)
    80001806:	f84a                	sd	s2,48(sp)
    80001808:	f44e                	sd	s3,40(sp)
    8000180a:	f052                	sd	s4,32(sp)
    8000180c:	ec56                	sd	s5,24(sp)
    8000180e:	e85a                	sd	s6,16(sp)
    80001810:	e45e                	sd	s7,8(sp)
    80001812:	0880                	addi	s0,sp,80
    80001814:	8a2a                	mv	s4,a0
    80001816:	8b2e                	mv	s6,a1
    80001818:	8bb2                	mv	s7,a2
    8000181a:	8936                	mv	s2,a3
    va0 = PGROUNDDOWN(srcva);
    8000181c:	7afd                	lui	s5,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    8000181e:	6985                	lui	s3,0x1
    80001820:	a825                	j	80001858 <copyinstr+0x5c>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    80001822:	00078023          	sb	zero,0(a5) # 1000 <_entry-0x7ffff000>
    80001826:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    80001828:	37fd                	addiw	a5,a5,-1
    8000182a:	0007851b          	sext.w	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    8000182e:	60a6                	ld	ra,72(sp)
    80001830:	6406                	ld	s0,64(sp)
    80001832:	74e2                	ld	s1,56(sp)
    80001834:	7942                	ld	s2,48(sp)
    80001836:	79a2                	ld	s3,40(sp)
    80001838:	7a02                	ld	s4,32(sp)
    8000183a:	6ae2                	ld	s5,24(sp)
    8000183c:	6b42                	ld	s6,16(sp)
    8000183e:	6ba2                	ld	s7,8(sp)
    80001840:	6161                	addi	sp,sp,80
    80001842:	8082                	ret
    80001844:	fff90713          	addi	a4,s2,-1 # fff <_entry-0x7ffff001>
    80001848:	9742                	add	a4,a4,a6
      --max;
    8000184a:	40b70933          	sub	s2,a4,a1
    srcva = va0 + PGSIZE;
    8000184e:	01348bb3          	add	s7,s1,s3
  while(got_null == 0 && max > 0){
    80001852:	04e58663          	beq	a1,a4,8000189e <copyinstr+0xa2>
{
    80001856:	8b3e                	mv	s6,a5
    va0 = PGROUNDDOWN(srcva);
    80001858:	015bf4b3          	and	s1,s7,s5
    pa0 = walkaddr(pagetable, va0);
    8000185c:	85a6                	mv	a1,s1
    8000185e:	8552                	mv	a0,s4
    80001860:	00000097          	auipc	ra,0x0
    80001864:	856080e7          	jalr	-1962(ra) # 800010b6 <walkaddr>
    if(pa0 == 0)
    80001868:	cd0d                	beqz	a0,800018a2 <copyinstr+0xa6>
    n = PGSIZE - (srcva - va0);
    8000186a:	417486b3          	sub	a3,s1,s7
    8000186e:	96ce                	add	a3,a3,s3
    if(n > max)
    80001870:	00d97363          	bgeu	s2,a3,80001876 <copyinstr+0x7a>
    80001874:	86ca                	mv	a3,s2
    char *p = (char *) (pa0 + (srcva - va0));
    80001876:	955e                	add	a0,a0,s7
    80001878:	8d05                	sub	a0,a0,s1
    while(n > 0){
    8000187a:	c695                	beqz	a3,800018a6 <copyinstr+0xaa>
    8000187c:	87da                	mv	a5,s6
    8000187e:	885a                	mv	a6,s6
      if(*p == '\0'){
    80001880:	41650633          	sub	a2,a0,s6
    while(n > 0){
    80001884:	96da                	add	a3,a3,s6
    80001886:	85be                	mv	a1,a5
      if(*p == '\0'){
    80001888:	00f60733          	add	a4,a2,a5
    8000188c:	00074703          	lbu	a4,0(a4) # fffffffffffff000 <end+0xffffffff7ffd7470>
    80001890:	db49                	beqz	a4,80001822 <copyinstr+0x26>
        *dst = *p;
    80001892:	00e78023          	sb	a4,0(a5)
      dst++;
    80001896:	0785                	addi	a5,a5,1
    while(n > 0){
    80001898:	fed797e3          	bne	a5,a3,80001886 <copyinstr+0x8a>
    8000189c:	b765                	j	80001844 <copyinstr+0x48>
    8000189e:	4781                	li	a5,0
    800018a0:	b761                	j	80001828 <copyinstr+0x2c>
      return -1;
    800018a2:	557d                	li	a0,-1
    800018a4:	b769                	j	8000182e <copyinstr+0x32>
    srcva = va0 + PGSIZE;
    800018a6:	6b85                	lui	s7,0x1
    800018a8:	9ba6                	add	s7,s7,s1
    800018aa:	87da                	mv	a5,s6
    800018ac:	b76d                	j	80001856 <copyinstr+0x5a>
  int got_null = 0;
    800018ae:	4781                	li	a5,0
  if(got_null){
    800018b0:	37fd                	addiw	a5,a5,-1
    800018b2:	0007851b          	sext.w	a0,a5
}
    800018b6:	8082                	ret

00000000800018b8 <time_slice_for_priority>:

#endif

#ifdef MLFQ
int time_slice_for_priority(int priority)
{
    800018b8:	1141                	addi	sp,sp,-16
    800018ba:	e422                	sd	s0,8(sp)
    800018bc:	0800                	addi	s0,sp,16
  switch (priority)
    800018be:	4709                	li	a4,2
    800018c0:	00e50e63          	beq	a0,a4,800018dc <time_slice_for_priority+0x24>
    800018c4:	87aa                	mv	a5,a0
  case 1:
    return 4;
  case 2:
    return 8;
  case 3:
    return 16;
    800018c6:	4541                	li	a0,16
  switch (priority)
    800018c8:	00f74b63          	blt	a4,a5,800018de <time_slice_for_priority+0x26>
    return 1;
    800018cc:	4505                	li	a0,1
  switch (priority)
    800018ce:	cb81                	beqz	a5,800018de <time_slice_for_priority+0x26>
    800018d0:	4705                	li	a4,1
    800018d2:	4511                	li	a0,4
    800018d4:	00e78563          	beq	a5,a4,800018de <time_slice_for_priority+0x26>
  default:
    return 16; // Default to the largest time slice
    800018d8:	4541                	li	a0,16
    800018da:	a011                	j	800018de <time_slice_for_priority+0x26>
    return 8;
    800018dc:	4521                	li	a0,8
  }
}
    800018de:	6422                	ld	s0,8(sp)
    800018e0:	0141                	addi	sp,sp,16
    800018e2:	8082                	ret

00000000800018e4 <proc_mapstacks>:

// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void proc_mapstacks(pagetable_t kpgtbl)
{
    800018e4:	7139                	addi	sp,sp,-64
    800018e6:	fc06                	sd	ra,56(sp)
    800018e8:	f822                	sd	s0,48(sp)
    800018ea:	f426                	sd	s1,40(sp)
    800018ec:	f04a                	sd	s2,32(sp)
    800018ee:	ec4e                	sd	s3,24(sp)
    800018f0:	e852                	sd	s4,16(sp)
    800018f2:	e456                	sd	s5,8(sp)
    800018f4:	e05a                	sd	s6,0(sp)
    800018f6:	0080                	addi	s0,sp,64
    800018f8:	8a2a                	mv	s4,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++)
    800018fa:	00012497          	auipc	s1,0x12
    800018fe:	2b648493          	addi	s1,s1,694 # 80013bb0 <proc>
  {
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    80001902:	8b26                	mv	s6,s1
    80001904:	faf8b937          	lui	s2,0xfaf8b
    80001908:	f8b90913          	addi	s2,s2,-117 # fffffffffaf8af8b <end+0xffffffff7af633fb>
    8000190c:	0932                	slli	s2,s2,0xc
    8000190e:	f8b90913          	addi	s2,s2,-117
    80001912:	0932                	slli	s2,s2,0xc
    80001914:	f8b90913          	addi	s2,s2,-117
    80001918:	0932                	slli	s2,s2,0xc
    8000191a:	f8b90913          	addi	s2,s2,-117
    8000191e:	040009b7          	lui	s3,0x4000
    80001922:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001924:	09b2                	slli	s3,s3,0xc
  for (p = proc; p < &proc[NPROC]; p++)
    80001926:	0001ba97          	auipc	s5,0x1b
    8000192a:	e8aa8a93          	addi	s5,s5,-374 # 8001c7b0 <tickslock>
    char *pa = kalloc();
    8000192e:	fffff097          	auipc	ra,0xfffff
    80001932:	21a080e7          	jalr	538(ra) # 80000b48 <kalloc>
    80001936:	862a                	mv	a2,a0
    if (pa == 0)
    80001938:	c121                	beqz	a0,80001978 <proc_mapstacks+0x94>
    uint64 va = KSTACK((int)(p - proc));
    8000193a:	416485b3          	sub	a1,s1,s6
    8000193e:	8591                	srai	a1,a1,0x4
    80001940:	032585b3          	mul	a1,a1,s2
    80001944:	2585                	addiw	a1,a1,1
    80001946:	00d5959b          	slliw	a1,a1,0xd
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    8000194a:	4719                	li	a4,6
    8000194c:	6685                	lui	a3,0x1
    8000194e:	40b985b3          	sub	a1,s3,a1
    80001952:	8552                	mv	a0,s4
    80001954:	00000097          	auipc	ra,0x0
    80001958:	844080e7          	jalr	-1980(ra) # 80001198 <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++)
    8000195c:	23048493          	addi	s1,s1,560
    80001960:	fd5497e3          	bne	s1,s5,8000192e <proc_mapstacks+0x4a>
  }
}
    80001964:	70e2                	ld	ra,56(sp)
    80001966:	7442                	ld	s0,48(sp)
    80001968:	74a2                	ld	s1,40(sp)
    8000196a:	7902                	ld	s2,32(sp)
    8000196c:	69e2                	ld	s3,24(sp)
    8000196e:	6a42                	ld	s4,16(sp)
    80001970:	6aa2                	ld	s5,8(sp)
    80001972:	6b02                	ld	s6,0(sp)
    80001974:	6121                	addi	sp,sp,64
    80001976:	8082                	ret
      panic("kalloc");
    80001978:	00007517          	auipc	a0,0x7
    8000197c:	84050513          	addi	a0,a0,-1984 # 800081b8 <etext+0x1b8>
    80001980:	fffff097          	auipc	ra,0xfffff
    80001984:	be0080e7          	jalr	-1056(ra) # 80000560 <panic>

0000000080001988 <procinit>:

// initialize the proc table.
void procinit(void)
{
    80001988:	7139                	addi	sp,sp,-64
    8000198a:	fc06                	sd	ra,56(sp)
    8000198c:	f822                	sd	s0,48(sp)
    8000198e:	f426                	sd	s1,40(sp)
    80001990:	f04a                	sd	s2,32(sp)
    80001992:	ec4e                	sd	s3,24(sp)
    80001994:	e852                	sd	s4,16(sp)
    80001996:	e456                	sd	s5,8(sp)
    80001998:	e05a                	sd	s6,0(sp)
    8000199a:	0080                	addi	s0,sp,64
  struct proc *p;

  initlock(&pid_lock, "nextpid");
    8000199c:	00007597          	auipc	a1,0x7
    800019a0:	82458593          	addi	a1,a1,-2012 # 800081c0 <etext+0x1c0>
    800019a4:	00012517          	auipc	a0,0x12
    800019a8:	ddc50513          	addi	a0,a0,-548 # 80013780 <pid_lock>
    800019ac:	fffff097          	auipc	ra,0xfffff
    800019b0:	1fc080e7          	jalr	508(ra) # 80000ba8 <initlock>
  initlock(&wait_lock, "wait_lock");
    800019b4:	00007597          	auipc	a1,0x7
    800019b8:	81458593          	addi	a1,a1,-2028 # 800081c8 <etext+0x1c8>
    800019bc:	00012517          	auipc	a0,0x12
    800019c0:	ddc50513          	addi	a0,a0,-548 # 80013798 <wait_lock>
    800019c4:	fffff097          	auipc	ra,0xfffff
    800019c8:	1e4080e7          	jalr	484(ra) # 80000ba8 <initlock>
  for (p = proc; p < &proc[NPROC]; p++)
    800019cc:	00012497          	auipc	s1,0x12
    800019d0:	1e448493          	addi	s1,s1,484 # 80013bb0 <proc>
  {
    initlock(&p->lock, "proc");
    800019d4:	00007b17          	auipc	s6,0x7
    800019d8:	804b0b13          	addi	s6,s6,-2044 # 800081d8 <etext+0x1d8>
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
    800019dc:	8aa6                	mv	s5,s1
    800019de:	faf8b937          	lui	s2,0xfaf8b
    800019e2:	f8b90913          	addi	s2,s2,-117 # fffffffffaf8af8b <end+0xffffffff7af633fb>
    800019e6:	0932                	slli	s2,s2,0xc
    800019e8:	f8b90913          	addi	s2,s2,-117
    800019ec:	0932                	slli	s2,s2,0xc
    800019ee:	f8b90913          	addi	s2,s2,-117
    800019f2:	0932                	slli	s2,s2,0xc
    800019f4:	f8b90913          	addi	s2,s2,-117
    800019f8:	040009b7          	lui	s3,0x4000
    800019fc:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    800019fe:	09b2                	slli	s3,s3,0xc
  for (p = proc; p < &proc[NPROC]; p++)
    80001a00:	0001ba17          	auipc	s4,0x1b
    80001a04:	db0a0a13          	addi	s4,s4,-592 # 8001c7b0 <tickslock>
    initlock(&p->lock, "proc");
    80001a08:	85da                	mv	a1,s6
    80001a0a:	8526                	mv	a0,s1
    80001a0c:	fffff097          	auipc	ra,0xfffff
    80001a10:	19c080e7          	jalr	412(ra) # 80000ba8 <initlock>
    p->state = UNUSED;
    80001a14:	0004ac23          	sw	zero,24(s1)
    p->kstack = KSTACK((int)(p - proc));
    80001a18:	415487b3          	sub	a5,s1,s5
    80001a1c:	8791                	srai	a5,a5,0x4
    80001a1e:	032787b3          	mul	a5,a5,s2
    80001a22:	2785                	addiw	a5,a5,1
    80001a24:	00d7979b          	slliw	a5,a5,0xd
    80001a28:	40f987b3          	sub	a5,s3,a5
    80001a2c:	e0bc                	sd	a5,64(s1)
  for (p = proc; p < &proc[NPROC]; p++)
    80001a2e:	23048493          	addi	s1,s1,560
    80001a32:	fd449be3          	bne	s1,s4,80001a08 <procinit+0x80>
  }
}
    80001a36:	70e2                	ld	ra,56(sp)
    80001a38:	7442                	ld	s0,48(sp)
    80001a3a:	74a2                	ld	s1,40(sp)
    80001a3c:	7902                	ld	s2,32(sp)
    80001a3e:	69e2                	ld	s3,24(sp)
    80001a40:	6a42                	ld	s4,16(sp)
    80001a42:	6aa2                	ld	s5,8(sp)
    80001a44:	6b02                	ld	s6,0(sp)
    80001a46:	6121                	addi	sp,sp,64
    80001a48:	8082                	ret

0000000080001a4a <cpuid>:

// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int cpuid()
{
    80001a4a:	1141                	addi	sp,sp,-16
    80001a4c:	e422                	sd	s0,8(sp)
    80001a4e:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80001a50:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001a52:	2501                	sext.w	a0,a0
    80001a54:	6422                	ld	s0,8(sp)
    80001a56:	0141                	addi	sp,sp,16
    80001a58:	8082                	ret

0000000080001a5a <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    80001a5a:	1141                	addi	sp,sp,-16
    80001a5c:	e422                	sd	s0,8(sp)
    80001a5e:	0800                	addi	s0,sp,16
    80001a60:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80001a62:	2781                	sext.w	a5,a5
    80001a64:	079e                	slli	a5,a5,0x7
  return c;
}
    80001a66:	00012517          	auipc	a0,0x12
    80001a6a:	d4a50513          	addi	a0,a0,-694 # 800137b0 <cpus>
    80001a6e:	953e                	add	a0,a0,a5
    80001a70:	6422                	ld	s0,8(sp)
    80001a72:	0141                	addi	sp,sp,16
    80001a74:	8082                	ret

0000000080001a76 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    80001a76:	1101                	addi	sp,sp,-32
    80001a78:	ec06                	sd	ra,24(sp)
    80001a7a:	e822                	sd	s0,16(sp)
    80001a7c:	e426                	sd	s1,8(sp)
    80001a7e:	1000                	addi	s0,sp,32
  push_off();
    80001a80:	fffff097          	auipc	ra,0xfffff
    80001a84:	16c080e7          	jalr	364(ra) # 80000bec <push_off>
    80001a88:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80001a8a:	2781                	sext.w	a5,a5
    80001a8c:	079e                	slli	a5,a5,0x7
    80001a8e:	00012717          	auipc	a4,0x12
    80001a92:	cf270713          	addi	a4,a4,-782 # 80013780 <pid_lock>
    80001a96:	97ba                	add	a5,a5,a4
    80001a98:	7b84                	ld	s1,48(a5)
  pop_off();
    80001a9a:	fffff097          	auipc	ra,0xfffff
    80001a9e:	1f2080e7          	jalr	498(ra) # 80000c8c <pop_off>
  return p;
}
    80001aa2:	8526                	mv	a0,s1
    80001aa4:	60e2                	ld	ra,24(sp)
    80001aa6:	6442                	ld	s0,16(sp)
    80001aa8:	64a2                	ld	s1,8(sp)
    80001aaa:	6105                	addi	sp,sp,32
    80001aac:	8082                	ret

0000000080001aae <forkret>:
}

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void forkret(void)
{
    80001aae:	1141                	addi	sp,sp,-16
    80001ab0:	e406                	sd	ra,8(sp)
    80001ab2:	e022                	sd	s0,0(sp)
    80001ab4:	0800                	addi	s0,sp,16
  static int first = 1;

  // Still holding p->lock from scheduler.
  release(&myproc()->lock);
    80001ab6:	00000097          	auipc	ra,0x0
    80001aba:	fc0080e7          	jalr	-64(ra) # 80001a76 <myproc>
    80001abe:	fffff097          	auipc	ra,0xfffff
    80001ac2:	22e080e7          	jalr	558(ra) # 80000cec <release>

  if (first)
    80001ac6:	0000a797          	auipc	a5,0xa
    80001aca:	9aa7a783          	lw	a5,-1622(a5) # 8000b470 <first.1>
    80001ace:	eb89                	bnez	a5,80001ae0 <forkret+0x32>
    // be run from main().
    first = 0;
    fsinit(ROOTDEV);
  }

  usertrapret();
    80001ad0:	00001097          	auipc	ra,0x1
    80001ad4:	022080e7          	jalr	34(ra) # 80002af2 <usertrapret>
}
    80001ad8:	60a2                	ld	ra,8(sp)
    80001ada:	6402                	ld	s0,0(sp)
    80001adc:	0141                	addi	sp,sp,16
    80001ade:	8082                	ret
    first = 0;
    80001ae0:	0000a797          	auipc	a5,0xa
    80001ae4:	9807a823          	sw	zero,-1648(a5) # 8000b470 <first.1>
    fsinit(ROOTDEV);
    80001ae8:	4505                	li	a0,1
    80001aea:	00002097          	auipc	ra,0x2
    80001aee:	0ec080e7          	jalr	236(ra) # 80003bd6 <fsinit>
    80001af2:	bff9                	j	80001ad0 <forkret+0x22>

0000000080001af4 <allocpid>:
{
    80001af4:	1101                	addi	sp,sp,-32
    80001af6:	ec06                	sd	ra,24(sp)
    80001af8:	e822                	sd	s0,16(sp)
    80001afa:	e426                	sd	s1,8(sp)
    80001afc:	e04a                	sd	s2,0(sp)
    80001afe:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001b00:	00012917          	auipc	s2,0x12
    80001b04:	c8090913          	addi	s2,s2,-896 # 80013780 <pid_lock>
    80001b08:	854a                	mv	a0,s2
    80001b0a:	fffff097          	auipc	ra,0xfffff
    80001b0e:	12e080e7          	jalr	302(ra) # 80000c38 <acquire>
  pid = nextpid;
    80001b12:	0000a797          	auipc	a5,0xa
    80001b16:	96278793          	addi	a5,a5,-1694 # 8000b474 <nextpid>
    80001b1a:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001b1c:	0014871b          	addiw	a4,s1,1
    80001b20:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001b22:	854a                	mv	a0,s2
    80001b24:	fffff097          	auipc	ra,0xfffff
    80001b28:	1c8080e7          	jalr	456(ra) # 80000cec <release>
}
    80001b2c:	8526                	mv	a0,s1
    80001b2e:	60e2                	ld	ra,24(sp)
    80001b30:	6442                	ld	s0,16(sp)
    80001b32:	64a2                	ld	s1,8(sp)
    80001b34:	6902                	ld	s2,0(sp)
    80001b36:	6105                	addi	sp,sp,32
    80001b38:	8082                	ret

0000000080001b3a <proc_pagetable>:
{
    80001b3a:	1101                	addi	sp,sp,-32
    80001b3c:	ec06                	sd	ra,24(sp)
    80001b3e:	e822                	sd	s0,16(sp)
    80001b40:	e426                	sd	s1,8(sp)
    80001b42:	e04a                	sd	s2,0(sp)
    80001b44:	1000                	addi	s0,sp,32
    80001b46:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001b48:	00000097          	auipc	ra,0x0
    80001b4c:	84a080e7          	jalr	-1974(ra) # 80001392 <uvmcreate>
    80001b50:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80001b52:	c121                	beqz	a0,80001b92 <proc_pagetable+0x58>
  if (mappages(pagetable, TRAMPOLINE, PGSIZE,
    80001b54:	4729                	li	a4,10
    80001b56:	00005697          	auipc	a3,0x5
    80001b5a:	4aa68693          	addi	a3,a3,1194 # 80007000 <_trampoline>
    80001b5e:	6605                	lui	a2,0x1
    80001b60:	040005b7          	lui	a1,0x4000
    80001b64:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b66:	05b2                	slli	a1,a1,0xc
    80001b68:	fffff097          	auipc	ra,0xfffff
    80001b6c:	590080e7          	jalr	1424(ra) # 800010f8 <mappages>
    80001b70:	02054863          	bltz	a0,80001ba0 <proc_pagetable+0x66>
  if (mappages(pagetable, TRAPFRAME, PGSIZE,
    80001b74:	4719                	li	a4,6
    80001b76:	05893683          	ld	a3,88(s2)
    80001b7a:	6605                	lui	a2,0x1
    80001b7c:	020005b7          	lui	a1,0x2000
    80001b80:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001b82:	05b6                	slli	a1,a1,0xd
    80001b84:	8526                	mv	a0,s1
    80001b86:	fffff097          	auipc	ra,0xfffff
    80001b8a:	572080e7          	jalr	1394(ra) # 800010f8 <mappages>
    80001b8e:	02054163          	bltz	a0,80001bb0 <proc_pagetable+0x76>
}
    80001b92:	8526                	mv	a0,s1
    80001b94:	60e2                	ld	ra,24(sp)
    80001b96:	6442                	ld	s0,16(sp)
    80001b98:	64a2                	ld	s1,8(sp)
    80001b9a:	6902                	ld	s2,0(sp)
    80001b9c:	6105                	addi	sp,sp,32
    80001b9e:	8082                	ret
    uvmfree(pagetable, 0);
    80001ba0:	4581                	li	a1,0
    80001ba2:	8526                	mv	a0,s1
    80001ba4:	00000097          	auipc	ra,0x0
    80001ba8:	a00080e7          	jalr	-1536(ra) # 800015a4 <uvmfree>
    return 0;
    80001bac:	4481                	li	s1,0
    80001bae:	b7d5                	j	80001b92 <proc_pagetable+0x58>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001bb0:	4681                	li	a3,0
    80001bb2:	4605                	li	a2,1
    80001bb4:	040005b7          	lui	a1,0x4000
    80001bb8:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001bba:	05b2                	slli	a1,a1,0xc
    80001bbc:	8526                	mv	a0,s1
    80001bbe:	fffff097          	auipc	ra,0xfffff
    80001bc2:	700080e7          	jalr	1792(ra) # 800012be <uvmunmap>
    uvmfree(pagetable, 0);
    80001bc6:	4581                	li	a1,0
    80001bc8:	8526                	mv	a0,s1
    80001bca:	00000097          	auipc	ra,0x0
    80001bce:	9da080e7          	jalr	-1574(ra) # 800015a4 <uvmfree>
    return 0;
    80001bd2:	4481                	li	s1,0
    80001bd4:	bf7d                	j	80001b92 <proc_pagetable+0x58>

0000000080001bd6 <proc_freepagetable>:
{
    80001bd6:	1101                	addi	sp,sp,-32
    80001bd8:	ec06                	sd	ra,24(sp)
    80001bda:	e822                	sd	s0,16(sp)
    80001bdc:	e426                	sd	s1,8(sp)
    80001bde:	e04a                	sd	s2,0(sp)
    80001be0:	1000                	addi	s0,sp,32
    80001be2:	84aa                	mv	s1,a0
    80001be4:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001be6:	4681                	li	a3,0
    80001be8:	4605                	li	a2,1
    80001bea:	040005b7          	lui	a1,0x4000
    80001bee:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001bf0:	05b2                	slli	a1,a1,0xc
    80001bf2:	fffff097          	auipc	ra,0xfffff
    80001bf6:	6cc080e7          	jalr	1740(ra) # 800012be <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001bfa:	4681                	li	a3,0
    80001bfc:	4605                	li	a2,1
    80001bfe:	020005b7          	lui	a1,0x2000
    80001c02:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001c04:	05b6                	slli	a1,a1,0xd
    80001c06:	8526                	mv	a0,s1
    80001c08:	fffff097          	auipc	ra,0xfffff
    80001c0c:	6b6080e7          	jalr	1718(ra) # 800012be <uvmunmap>
  uvmfree(pagetable, sz);
    80001c10:	85ca                	mv	a1,s2
    80001c12:	8526                	mv	a0,s1
    80001c14:	00000097          	auipc	ra,0x0
    80001c18:	990080e7          	jalr	-1648(ra) # 800015a4 <uvmfree>
}
    80001c1c:	60e2                	ld	ra,24(sp)
    80001c1e:	6442                	ld	s0,16(sp)
    80001c20:	64a2                	ld	s1,8(sp)
    80001c22:	6902                	ld	s2,0(sp)
    80001c24:	6105                	addi	sp,sp,32
    80001c26:	8082                	ret

0000000080001c28 <freeproc>:
{
    80001c28:	1101                	addi	sp,sp,-32
    80001c2a:	ec06                	sd	ra,24(sp)
    80001c2c:	e822                	sd	s0,16(sp)
    80001c2e:	e426                	sd	s1,8(sp)
    80001c30:	1000                	addi	s0,sp,32
    80001c32:	84aa                	mv	s1,a0
  if (p->trapframe)
    80001c34:	6d28                	ld	a0,88(a0)
    80001c36:	c509                	beqz	a0,80001c40 <freeproc+0x18>
    kfree((void *)p->trapframe);
    80001c38:	fffff097          	auipc	ra,0xfffff
    80001c3c:	e12080e7          	jalr	-494(ra) # 80000a4a <kfree>
  p->trapframe = 0;
    80001c40:	0404bc23          	sd	zero,88(s1)
  if (p->pagetable)
    80001c44:	68a8                	ld	a0,80(s1)
    80001c46:	c511                	beqz	a0,80001c52 <freeproc+0x2a>
    proc_freepagetable(p->pagetable, p->sz);
    80001c48:	64ac                	ld	a1,72(s1)
    80001c4a:	00000097          	auipc	ra,0x0
    80001c4e:	f8c080e7          	jalr	-116(ra) # 80001bd6 <proc_freepagetable>
  p->pagetable = 0;
    80001c52:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001c56:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001c5a:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    80001c5e:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    80001c62:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001c66:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001c6a:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001c6e:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001c72:	0004ac23          	sw	zero,24(s1)
}
    80001c76:	60e2                	ld	ra,24(sp)
    80001c78:	6442                	ld	s0,16(sp)
    80001c7a:	64a2                	ld	s1,8(sp)
    80001c7c:	6105                	addi	sp,sp,32
    80001c7e:	8082                	ret

0000000080001c80 <allocproc>:
{
    80001c80:	1101                	addi	sp,sp,-32
    80001c82:	ec06                	sd	ra,24(sp)
    80001c84:	e822                	sd	s0,16(sp)
    80001c86:	e426                	sd	s1,8(sp)
    80001c88:	e04a                	sd	s2,0(sp)
    80001c8a:	1000                	addi	s0,sp,32
  for (p = proc; p < &proc[NPROC]; p++)
    80001c8c:	00012497          	auipc	s1,0x12
    80001c90:	f2448493          	addi	s1,s1,-220 # 80013bb0 <proc>
    80001c94:	0001b917          	auipc	s2,0x1b
    80001c98:	b1c90913          	addi	s2,s2,-1252 # 8001c7b0 <tickslock>
    acquire(&p->lock);
    80001c9c:	8526                	mv	a0,s1
    80001c9e:	fffff097          	auipc	ra,0xfffff
    80001ca2:	f9a080e7          	jalr	-102(ra) # 80000c38 <acquire>
    if (p->state == UNUSED)
    80001ca6:	4c9c                	lw	a5,24(s1)
    80001ca8:	cf81                	beqz	a5,80001cc0 <allocproc+0x40>
      release(&p->lock);
    80001caa:	8526                	mv	a0,s1
    80001cac:	fffff097          	auipc	ra,0xfffff
    80001cb0:	040080e7          	jalr	64(ra) # 80000cec <release>
  for (p = proc; p < &proc[NPROC]; p++)
    80001cb4:	23048493          	addi	s1,s1,560
    80001cb8:	ff2492e3          	bne	s1,s2,80001c9c <allocproc+0x1c>
  return 0;
    80001cbc:	4481                	li	s1,0
    80001cbe:	a84d                	j	80001d70 <allocproc+0xf0>
  p->pid = allocpid();
    80001cc0:	00000097          	auipc	ra,0x0
    80001cc4:	e34080e7          	jalr	-460(ra) # 80001af4 <allocpid>
    80001cc8:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001cca:	4785                	li	a5,1
    80001ccc:	cc9c                	sw	a5,24(s1)
  for (int i = 0; i < 31; i++)
    80001cce:	17448793          	addi	a5,s1,372
    80001cd2:	1f048713          	addi	a4,s1,496
    p->syscall_count[i] = 0;
    80001cd6:	0007a023          	sw	zero,0(a5)
  for (int i = 0; i < 31; i++)
    80001cda:	0791                	addi	a5,a5,4
    80001cdc:	fee79de3          	bne	a5,a4,80001cd6 <allocproc+0x56>
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0)
    80001ce0:	fffff097          	auipc	ra,0xfffff
    80001ce4:	e68080e7          	jalr	-408(ra) # 80000b48 <kalloc>
    80001ce8:	892a                	mv	s2,a0
    80001cea:	eca8                	sd	a0,88(s1)
    80001cec:	c949                	beqz	a0,80001d7e <allocproc+0xfe>
  p->pagetable = proc_pagetable(p);
    80001cee:	8526                	mv	a0,s1
    80001cf0:	00000097          	auipc	ra,0x0
    80001cf4:	e4a080e7          	jalr	-438(ra) # 80001b3a <proc_pagetable>
    80001cf8:	892a                	mv	s2,a0
    80001cfa:	e8a8                	sd	a0,80(s1)
  if (p->pagetable == 0)
    80001cfc:	cd49                	beqz	a0,80001d96 <allocproc+0x116>
  memset(&p->context, 0, sizeof(p->context));
    80001cfe:	07000613          	li	a2,112
    80001d02:	4581                	li	a1,0
    80001d04:	06048513          	addi	a0,s1,96
    80001d08:	fffff097          	auipc	ra,0xfffff
    80001d0c:	02c080e7          	jalr	44(ra) # 80000d34 <memset>
  p->context.ra = (uint64)forkret;
    80001d10:	00000797          	auipc	a5,0x0
    80001d14:	d9e78793          	addi	a5,a5,-610 # 80001aae <forkret>
    80001d18:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001d1a:	60bc                	ld	a5,64(s1)
    80001d1c:	6705                	lui	a4,0x1
    80001d1e:	97ba                	add	a5,a5,a4
    80001d20:	f4bc                	sd	a5,104(s1)
  p->rtime = 0;
    80001d22:	1604a423          	sw	zero,360(s1)
  p->etime = 0;
    80001d26:	1604a823          	sw	zero,368(s1)
  p->ctime = ticks;
    80001d2a:	00009917          	auipc	s2,0x9
    80001d2e:	7e692903          	lw	s2,2022(s2) # 8000b510 <ticks>
    80001d32:	1724a623          	sw	s2,364(s1)
  p->ticks = 0;
    80001d36:	2004a023          	sw	zero,512(s1)
  p->alarm_interval = 0;
    80001d3a:	1e04aa23          	sw	zero,500(s1)
  p->check_if_in_alarm = 0;
    80001d3e:	2004a223          	sw	zero,516(s1)
  p->priority = 0; // Default value
    80001d42:	2204a023          	sw	zero,544(s1)
  p->remaining_ticks = time_slice_for_priority(0);
    80001d46:	4501                	li	a0,0
    80001d48:	00000097          	auipc	ra,0x0
    80001d4c:	b70080e7          	jalr	-1168(ra) # 800018b8 <time_slice_for_priority>
    80001d50:	22a4a223          	sw	a0,548(s1)
  if (p->pid >= 4 && p->pid <= 13)
    80001d54:	588c                	lw	a1,48(s1)
    80001d56:	ffc5871b          	addiw	a4,a1,-4
    80001d5a:	47a5                	li	a5,9
    80001d5c:	04e7f963          	bgeu	a5,a4,80001dae <allocproc+0x12e>
  p->arrival_time_in_queue = ticks;
    80001d60:	00009797          	auipc	a5,0x9
    80001d64:	7b07a783          	lw	a5,1968(a5) # 8000b510 <ticks>
    80001d68:	22f4a423          	sw	a5,552(s1)
  p->run_time_in_queue = 0;
    80001d6c:	2204a623          	sw	zero,556(s1)
}
    80001d70:	8526                	mv	a0,s1
    80001d72:	60e2                	ld	ra,24(sp)
    80001d74:	6442                	ld	s0,16(sp)
    80001d76:	64a2                	ld	s1,8(sp)
    80001d78:	6902                	ld	s2,0(sp)
    80001d7a:	6105                	addi	sp,sp,32
    80001d7c:	8082                	ret
    freeproc(p);
    80001d7e:	8526                	mv	a0,s1
    80001d80:	00000097          	auipc	ra,0x0
    80001d84:	ea8080e7          	jalr	-344(ra) # 80001c28 <freeproc>
    release(&p->lock);
    80001d88:	8526                	mv	a0,s1
    80001d8a:	fffff097          	auipc	ra,0xfffff
    80001d8e:	f62080e7          	jalr	-158(ra) # 80000cec <release>
    return 0;
    80001d92:	84ca                	mv	s1,s2
    80001d94:	bff1                	j	80001d70 <allocproc+0xf0>
    freeproc(p);
    80001d96:	8526                	mv	a0,s1
    80001d98:	00000097          	auipc	ra,0x0
    80001d9c:	e90080e7          	jalr	-368(ra) # 80001c28 <freeproc>
    release(&p->lock);
    80001da0:	8526                	mv	a0,s1
    80001da2:	fffff097          	auipc	ra,0xfffff
    80001da6:	f4a080e7          	jalr	-182(ra) # 80000cec <release>
    return 0;
    80001daa:	84ca                	mv	s1,s2
    80001dac:	b7d1                	j	80001d70 <allocproc+0xf0>
    printf("Process pid: %d, Queue_number:%d, CPU_ticks:%d\n", p->pid, p->priority, ticks);
    80001dae:	86ca                	mv	a3,s2
    80001db0:	4601                	li	a2,0
    80001db2:	00006517          	auipc	a0,0x6
    80001db6:	42e50513          	addi	a0,a0,1070 # 800081e0 <etext+0x1e0>
    80001dba:	ffffe097          	auipc	ra,0xffffe
    80001dbe:	7f0080e7          	jalr	2032(ra) # 800005aa <printf>
    80001dc2:	bf79                	j	80001d60 <allocproc+0xe0>

0000000080001dc4 <userinit>:
{
    80001dc4:	1101                	addi	sp,sp,-32
    80001dc6:	ec06                	sd	ra,24(sp)
    80001dc8:	e822                	sd	s0,16(sp)
    80001dca:	e426                	sd	s1,8(sp)
    80001dcc:	1000                	addi	s0,sp,32
  p = allocproc();
    80001dce:	00000097          	auipc	ra,0x0
    80001dd2:	eb2080e7          	jalr	-334(ra) # 80001c80 <allocproc>
    80001dd6:	84aa                	mv	s1,a0
  initproc = p;
    80001dd8:	00009797          	auipc	a5,0x9
    80001ddc:	72a7b823          	sd	a0,1840(a5) # 8000b508 <initproc>
  uvmfirst(p->pagetable, initcode, sizeof(initcode));
    80001de0:	03400613          	li	a2,52
    80001de4:	00009597          	auipc	a1,0x9
    80001de8:	69c58593          	addi	a1,a1,1692 # 8000b480 <initcode>
    80001dec:	6928                	ld	a0,80(a0)
    80001dee:	fffff097          	auipc	ra,0xfffff
    80001df2:	5d2080e7          	jalr	1490(ra) # 800013c0 <uvmfirst>
  p->sz = PGSIZE;
    80001df6:	6785                	lui	a5,0x1
    80001df8:	e4bc                	sd	a5,72(s1)
  p->trapframe->epc = 0;     // user program counter
    80001dfa:	6cb8                	ld	a4,88(s1)
    80001dfc:	00073c23          	sd	zero,24(a4) # 1018 <_entry-0x7fffefe8>
  p->trapframe->sp = PGSIZE; // user stack pointer
    80001e00:	6cb8                	ld	a4,88(s1)
    80001e02:	fb1c                	sd	a5,48(a4)
  safestrcpy(p->name, "initcode", sizeof(p->name));
    80001e04:	4641                	li	a2,16
    80001e06:	00006597          	auipc	a1,0x6
    80001e0a:	40a58593          	addi	a1,a1,1034 # 80008210 <etext+0x210>
    80001e0e:	15848513          	addi	a0,s1,344
    80001e12:	fffff097          	auipc	ra,0xfffff
    80001e16:	064080e7          	jalr	100(ra) # 80000e76 <safestrcpy>
  p->cwd = namei("/");
    80001e1a:	00006517          	auipc	a0,0x6
    80001e1e:	40650513          	addi	a0,a0,1030 # 80008220 <etext+0x220>
    80001e22:	00003097          	auipc	ra,0x3
    80001e26:	806080e7          	jalr	-2042(ra) # 80004628 <namei>
    80001e2a:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001e2e:	478d                	li	a5,3
    80001e30:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001e32:	8526                	mv	a0,s1
    80001e34:	fffff097          	auipc	ra,0xfffff
    80001e38:	eb8080e7          	jalr	-328(ra) # 80000cec <release>
}
    80001e3c:	60e2                	ld	ra,24(sp)
    80001e3e:	6442                	ld	s0,16(sp)
    80001e40:	64a2                	ld	s1,8(sp)
    80001e42:	6105                	addi	sp,sp,32
    80001e44:	8082                	ret

0000000080001e46 <growproc>:
{
    80001e46:	1101                	addi	sp,sp,-32
    80001e48:	ec06                	sd	ra,24(sp)
    80001e4a:	e822                	sd	s0,16(sp)
    80001e4c:	e426                	sd	s1,8(sp)
    80001e4e:	e04a                	sd	s2,0(sp)
    80001e50:	1000                	addi	s0,sp,32
    80001e52:	892a                	mv	s2,a0
  struct proc *p = myproc();
    80001e54:	00000097          	auipc	ra,0x0
    80001e58:	c22080e7          	jalr	-990(ra) # 80001a76 <myproc>
    80001e5c:	84aa                	mv	s1,a0
  sz = p->sz;
    80001e5e:	652c                	ld	a1,72(a0)
  if (n > 0)
    80001e60:	01204c63          	bgtz	s2,80001e78 <growproc+0x32>
  else if (n < 0)
    80001e64:	02094663          	bltz	s2,80001e90 <growproc+0x4a>
  p->sz = sz;
    80001e68:	e4ac                	sd	a1,72(s1)
  return 0;
    80001e6a:	4501                	li	a0,0
}
    80001e6c:	60e2                	ld	ra,24(sp)
    80001e6e:	6442                	ld	s0,16(sp)
    80001e70:	64a2                	ld	s1,8(sp)
    80001e72:	6902                	ld	s2,0(sp)
    80001e74:	6105                	addi	sp,sp,32
    80001e76:	8082                	ret
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0)
    80001e78:	4691                	li	a3,4
    80001e7a:	00b90633          	add	a2,s2,a1
    80001e7e:	6928                	ld	a0,80(a0)
    80001e80:	fffff097          	auipc	ra,0xfffff
    80001e84:	5fa080e7          	jalr	1530(ra) # 8000147a <uvmalloc>
    80001e88:	85aa                	mv	a1,a0
    80001e8a:	fd79                	bnez	a0,80001e68 <growproc+0x22>
      return -1;
    80001e8c:	557d                	li	a0,-1
    80001e8e:	bff9                	j	80001e6c <growproc+0x26>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001e90:	00b90633          	add	a2,s2,a1
    80001e94:	6928                	ld	a0,80(a0)
    80001e96:	fffff097          	auipc	ra,0xfffff
    80001e9a:	59c080e7          	jalr	1436(ra) # 80001432 <uvmdealloc>
    80001e9e:	85aa                	mv	a1,a0
    80001ea0:	b7e1                	j	80001e68 <growproc+0x22>

0000000080001ea2 <fork>:
{
    80001ea2:	7139                	addi	sp,sp,-64
    80001ea4:	fc06                	sd	ra,56(sp)
    80001ea6:	f822                	sd	s0,48(sp)
    80001ea8:	f04a                	sd	s2,32(sp)
    80001eaa:	e456                	sd	s5,8(sp)
    80001eac:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001eae:	00000097          	auipc	ra,0x0
    80001eb2:	bc8080e7          	jalr	-1080(ra) # 80001a76 <myproc>
    80001eb6:	8aaa                	mv	s5,a0
  if ((np = allocproc()) == 0)
    80001eb8:	00000097          	auipc	ra,0x0
    80001ebc:	dc8080e7          	jalr	-568(ra) # 80001c80 <allocproc>
    80001ec0:	14050e63          	beqz	a0,8000201c <fork+0x17a>
    80001ec4:	ec4e                	sd	s3,24(sp)
    80001ec6:	89aa                	mv	s3,a0
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0)
    80001ec8:	048ab603          	ld	a2,72(s5)
    80001ecc:	692c                	ld	a1,80(a0)
    80001ece:	050ab503          	ld	a0,80(s5)
    80001ed2:	fffff097          	auipc	ra,0xfffff
    80001ed6:	70c080e7          	jalr	1804(ra) # 800015de <uvmcopy>
    80001eda:	06054a63          	bltz	a0,80001f4e <fork+0xac>
    80001ede:	f426                	sd	s1,40(sp)
    80001ee0:	e852                	sd	s4,16(sp)
  np->sz = p->sz;
    80001ee2:	048ab783          	ld	a5,72(s5)
    80001ee6:	04f9b423          	sd	a5,72(s3)
  np->priority = 0; // Child will have zero priority initially
    80001eea:	2209a023          	sw	zero,544(s3)
  np->remaining_ticks = time_slice_for_priority(0);
    80001eee:	4501                	li	a0,0
    80001ef0:	00000097          	auipc	ra,0x0
    80001ef4:	9c8080e7          	jalr	-1592(ra) # 800018b8 <time_slice_for_priority>
    80001ef8:	22a9a223          	sw	a0,548(s3)
  if (np->pid >= 4 && np->pid <= 13)
    80001efc:	0309a583          	lw	a1,48(s3)
    80001f00:	ffc5871b          	addiw	a4,a1,-4
    80001f04:	47a5                	li	a5,9
    80001f06:	06e7f163          	bgeu	a5,a4,80001f68 <fork+0xc6>
  *(np->trapframe) = *(p->trapframe);
    80001f0a:	058ab683          	ld	a3,88(s5)
    80001f0e:	87b6                	mv	a5,a3
    80001f10:	0589b703          	ld	a4,88(s3)
    80001f14:	12068693          	addi	a3,a3,288
    80001f18:	0007b803          	ld	a6,0(a5) # 1000 <_entry-0x7ffff000>
    80001f1c:	6788                	ld	a0,8(a5)
    80001f1e:	6b8c                	ld	a1,16(a5)
    80001f20:	6f90                	ld	a2,24(a5)
    80001f22:	01073023          	sd	a6,0(a4)
    80001f26:	e708                	sd	a0,8(a4)
    80001f28:	eb0c                	sd	a1,16(a4)
    80001f2a:	ef10                	sd	a2,24(a4)
    80001f2c:	02078793          	addi	a5,a5,32
    80001f30:	02070713          	addi	a4,a4,32
    80001f34:	fed792e3          	bne	a5,a3,80001f18 <fork+0x76>
  np->trapframe->a0 = 0;
    80001f38:	0589b783          	ld	a5,88(s3)
    80001f3c:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    80001f40:	0d0a8493          	addi	s1,s5,208
    80001f44:	0d098913          	addi	s2,s3,208
    80001f48:	150a8a13          	addi	s4,s5,336
    80001f4c:	a081                	j	80001f8c <fork+0xea>
    freeproc(np);
    80001f4e:	854e                	mv	a0,s3
    80001f50:	00000097          	auipc	ra,0x0
    80001f54:	cd8080e7          	jalr	-808(ra) # 80001c28 <freeproc>
    release(&np->lock);
    80001f58:	854e                	mv	a0,s3
    80001f5a:	fffff097          	auipc	ra,0xfffff
    80001f5e:	d92080e7          	jalr	-622(ra) # 80000cec <release>
    return -1;
    80001f62:	597d                	li	s2,-1
    80001f64:	69e2                	ld	s3,24(sp)
    80001f66:	a065                	j	8000200e <fork+0x16c>
    printf("Process pid: %d, Queue_number:%d, CPU_ticks:%d\n", np->pid, np->priority, ticks);
    80001f68:	00009697          	auipc	a3,0x9
    80001f6c:	5a86a683          	lw	a3,1448(a3) # 8000b510 <ticks>
    80001f70:	4601                	li	a2,0
    80001f72:	00006517          	auipc	a0,0x6
    80001f76:	26e50513          	addi	a0,a0,622 # 800081e0 <etext+0x1e0>
    80001f7a:	ffffe097          	auipc	ra,0xffffe
    80001f7e:	630080e7          	jalr	1584(ra) # 800005aa <printf>
    80001f82:	b761                	j	80001f0a <fork+0x68>
  for (i = 0; i < NOFILE; i++)
    80001f84:	04a1                	addi	s1,s1,8
    80001f86:	0921                	addi	s2,s2,8
    80001f88:	01448b63          	beq	s1,s4,80001f9e <fork+0xfc>
    if (p->ofile[i])
    80001f8c:	6088                	ld	a0,0(s1)
    80001f8e:	d97d                	beqz	a0,80001f84 <fork+0xe2>
      np->ofile[i] = filedup(p->ofile[i]);
    80001f90:	00003097          	auipc	ra,0x3
    80001f94:	d10080e7          	jalr	-752(ra) # 80004ca0 <filedup>
    80001f98:	00a93023          	sd	a0,0(s2)
    80001f9c:	b7e5                	j	80001f84 <fork+0xe2>
  np->cwd = idup(p->cwd);
    80001f9e:	150ab503          	ld	a0,336(s5)
    80001fa2:	00002097          	auipc	ra,0x2
    80001fa6:	e7a080e7          	jalr	-390(ra) # 80003e1c <idup>
    80001faa:	14a9b823          	sd	a0,336(s3)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001fae:	4641                	li	a2,16
    80001fb0:	158a8593          	addi	a1,s5,344
    80001fb4:	15898513          	addi	a0,s3,344
    80001fb8:	fffff097          	auipc	ra,0xfffff
    80001fbc:	ebe080e7          	jalr	-322(ra) # 80000e76 <safestrcpy>
  pid = np->pid;
    80001fc0:	0309a903          	lw	s2,48(s3)
  release(&np->lock);
    80001fc4:	854e                	mv	a0,s3
    80001fc6:	fffff097          	auipc	ra,0xfffff
    80001fca:	d26080e7          	jalr	-730(ra) # 80000cec <release>
  acquire(&wait_lock);
    80001fce:	00011497          	auipc	s1,0x11
    80001fd2:	7ca48493          	addi	s1,s1,1994 # 80013798 <wait_lock>
    80001fd6:	8526                	mv	a0,s1
    80001fd8:	fffff097          	auipc	ra,0xfffff
    80001fdc:	c60080e7          	jalr	-928(ra) # 80000c38 <acquire>
  np->parent = p;
    80001fe0:	0359bc23          	sd	s5,56(s3)
  release(&wait_lock);
    80001fe4:	8526                	mv	a0,s1
    80001fe6:	fffff097          	auipc	ra,0xfffff
    80001fea:	d06080e7          	jalr	-762(ra) # 80000cec <release>
  acquire(&np->lock);
    80001fee:	854e                	mv	a0,s3
    80001ff0:	fffff097          	auipc	ra,0xfffff
    80001ff4:	c48080e7          	jalr	-952(ra) # 80000c38 <acquire>
  np->state = RUNNABLE;
    80001ff8:	478d                	li	a5,3
    80001ffa:	00f9ac23          	sw	a5,24(s3)
  release(&np->lock);
    80001ffe:	854e                	mv	a0,s3
    80002000:	fffff097          	auipc	ra,0xfffff
    80002004:	cec080e7          	jalr	-788(ra) # 80000cec <release>
  return pid;
    80002008:	74a2                	ld	s1,40(sp)
    8000200a:	69e2                	ld	s3,24(sp)
    8000200c:	6a42                	ld	s4,16(sp)
}
    8000200e:	854a                	mv	a0,s2
    80002010:	70e2                	ld	ra,56(sp)
    80002012:	7442                	ld	s0,48(sp)
    80002014:	7902                	ld	s2,32(sp)
    80002016:	6aa2                	ld	s5,8(sp)
    80002018:	6121                	addi	sp,sp,64
    8000201a:	8082                	ret
    return -1;
    8000201c:	597d                	li	s2,-1
    8000201e:	bfc5                	j	8000200e <fork+0x16c>

0000000080002020 <scheduler>:
{
    80002020:	711d                	addi	sp,sp,-96
    80002022:	ec86                	sd	ra,88(sp)
    80002024:	e8a2                	sd	s0,80(sp)
    80002026:	e4a6                	sd	s1,72(sp)
    80002028:	e0ca                	sd	s2,64(sp)
    8000202a:	fc4e                	sd	s3,56(sp)
    8000202c:	f852                	sd	s4,48(sp)
    8000202e:	f456                	sd	s5,40(sp)
    80002030:	f05a                	sd	s6,32(sp)
    80002032:	ec5e                	sd	s7,24(sp)
    80002034:	e862                	sd	s8,16(sp)
    80002036:	e466                	sd	s9,8(sp)
    80002038:	e06a                	sd	s10,0(sp)
    8000203a:	1080                	addi	s0,sp,96
    8000203c:	8792                	mv	a5,tp
  int id = r_tp();
    8000203e:	2781                	sext.w	a5,a5
  c->proc = 0;
    80002040:	00779c13          	slli	s8,a5,0x7
    80002044:	00011717          	auipc	a4,0x11
    80002048:	73c70713          	addi	a4,a4,1852 # 80013780 <pid_lock>
    8000204c:	9762                	add	a4,a4,s8
    8000204e:	02073823          	sd	zero,48(a4)
      swtch(&c->context, &selected_process->context);
    80002052:	00011717          	auipc	a4,0x11
    80002056:	76670713          	addi	a4,a4,1894 # 800137b8 <cpus+0x8>
    8000205a:	9c3a                	add	s8,s8,a4
          printf("Process pid: %d, Queue_number:%d, CPU_ticks:%d\n", p->pid, p->priority, ticks);
    8000205c:	00009b17          	auipc	s6,0x9
    80002060:	4b4b0b13          	addi	s6,s6,1204 # 8000b510 <ticks>
    for (p = proc; p < &proc[NPROC]; p++)
    80002064:	0001a997          	auipc	s3,0x1a
    80002068:	74c98993          	addi	s3,s3,1868 # 8001c7b0 <tickslock>
      c->proc = selected_process;
    8000206c:	079e                	slli	a5,a5,0x7
    8000206e:	00011b97          	auipc	s7,0x11
    80002072:	712b8b93          	addi	s7,s7,1810 # 80013780 <pid_lock>
    80002076:	9bbe                	add	s7,s7,a5
    80002078:	a8d1                	j	8000214c <scheduler+0x12c>
        p->remaining_ticks = time_slice_for_priority(p->priority);
    8000207a:	2204a503          	lw	a0,544(s1)
    8000207e:	00000097          	auipc	ra,0x0
    80002082:	83a080e7          	jalr	-1990(ra) # 800018b8 <time_slice_for_priority>
    80002086:	22a4a223          	sw	a0,548(s1)
        p->arrival_time_in_queue = 0;
    8000208a:	2204a423          	sw	zero,552(s1)
        p->run_time_in_queue = 0;
    8000208e:	2204a623          	sw	zero,556(s1)
        release(&p->lock);
    80002092:	8526                	mv	a0,s1
    80002094:	fffff097          	auipc	ra,0xfffff
    80002098:	c58080e7          	jalr	-936(ra) # 80000cec <release>
    for (p = proc; p < &proc[NPROC]; p++)
    8000209c:	23048493          	addi	s1,s1,560
    800020a0:	05348c63          	beq	s1,s3,800020f8 <scheduler+0xd8>
      if (p->state == RUNNABLE && (time_slice_for_priority(p->priority) - p->remaining_ticks >= priority_boost_time) && p->priority != 0) // If the process has no ticks remaining
    800020a4:	4c9c                	lw	a5,24(s1)
    800020a6:	ff279be3          	bne	a5,s2,8000209c <scheduler+0x7c>
    800020aa:	2204ad03          	lw	s10,544(s1)
    800020ae:	856a                	mv	a0,s10
    800020b0:	00000097          	auipc	ra,0x0
    800020b4:	808080e7          	jalr	-2040(ra) # 800018b8 <time_slice_for_priority>
    800020b8:	2244a783          	lw	a5,548(s1)
    800020bc:	9d1d                	subw	a0,a0,a5
    800020be:	fcaa5fe3          	bge	s4,a0,8000209c <scheduler+0x7c>
    800020c2:	fc0d0de3          	beqz	s10,8000209c <scheduler+0x7c>
        acquire(&p->lock);
    800020c6:	8526                	mv	a0,s1
    800020c8:	fffff097          	auipc	ra,0xfffff
    800020cc:	b70080e7          	jalr	-1168(ra) # 80000c38 <acquire>
        p->priority--;
    800020d0:	2204a783          	lw	a5,544(s1)
    800020d4:	37fd                	addiw	a5,a5,-1
    800020d6:	0007861b          	sext.w	a2,a5
    800020da:	22f4a023          	sw	a5,544(s1)
        if (p->pid >= 4 && p->pid <= 13)
    800020de:	588c                	lw	a1,48(s1)
    800020e0:	ffc5879b          	addiw	a5,a1,-4
    800020e4:	f8fcebe3          	bltu	s9,a5,8000207a <scheduler+0x5a>
          printf("Process pid: %d, Queue_number:%d, CPU_ticks:%d\n", p->pid, p->priority, ticks);
    800020e8:	000b2683          	lw	a3,0(s6)
    800020ec:	8556                	mv	a0,s5
    800020ee:	ffffe097          	auipc	ra,0xffffe
    800020f2:	4bc080e7          	jalr	1212(ra) # 800005aa <printf>
    800020f6:	b751                	j	8000207a <scheduler+0x5a>
    struct proc *selected_process = 0;
    800020f8:	4481                	li	s1,0
    for (p = proc; p < &proc[NPROC]; p++)
    800020fa:	00012797          	auipc	a5,0x12
    800020fe:	ab678793          	addi	a5,a5,-1354 # 80013bb0 <proc>
    80002102:	a831                	j	8000211e <scheduler+0xfe>
      if (p->state == RUNNABLE && selected_process == 0)
    80002104:	c8f9                	beqz	s1,800021da <scheduler+0x1ba>
      else if (p->state == RUNNABLE && selected_process != 0 && selected_process->priority < p->priority) // lesser the priority_value more the priority
    80002106:	2204a683          	lw	a3,544(s1)
    8000210a:	2207a703          	lw	a4,544(a5)
    8000210e:	0ce6c863          	blt	a3,a4,800021de <scheduler+0x1be>
      else if (p->state == RUNNABLE && selected_process != 0 && selected_process->priority == p->priority && p->arrival_time_in_queue < selected_process->arrival_time_in_queue)
    80002112:	06e68063          	beq	a3,a4,80002172 <scheduler+0x152>
    for (p = proc; p < &proc[NPROC]; p++)
    80002116:	23078793          	addi	a5,a5,560
    8000211a:	01378a63          	beq	a5,s3,8000212e <scheduler+0x10e>
      if (p->state == RUNNABLE && selected_process == 0)
    8000211e:	4f98                	lw	a4,24(a5)
    80002120:	ff2702e3          	beq	a4,s2,80002104 <scheduler+0xe4>
    for (p = proc; p < &proc[NPROC]; p++)
    80002124:	23078793          	addi	a5,a5,560
    80002128:	ff379be3          	bne	a5,s3,8000211e <scheduler+0xfe>
    if (selected_process == 0)
    8000212c:	c49d                	beqz	s1,8000215a <scheduler+0x13a>
    acquire(&selected_process->lock);
    8000212e:	8926                	mv	s2,s1
    80002130:	8526                	mv	a0,s1
    80002132:	fffff097          	auipc	ra,0xfffff
    80002136:	b06080e7          	jalr	-1274(ra) # 80000c38 <acquire>
    if (selected_process->state == RUNNABLE)
    8000213a:	4c98                	lw	a4,24(s1)
    8000213c:	478d                	li	a5,3
    8000213e:	04f70263          	beq	a4,a5,80002182 <scheduler+0x162>
    release(&selected_process->lock);
    80002142:	854a                	mv	a0,s2
    80002144:	fffff097          	auipc	ra,0xfffff
    80002148:	ba8080e7          	jalr	-1112(ra) # 80000cec <release>
      if (p->state == RUNNABLE && (time_slice_for_priority(p->priority) - p->remaining_ticks >= priority_boost_time) && p->priority != 0) // If the process has no ticks remaining
    8000214c:	490d                	li	s2,3
    8000214e:	02f00a13          	li	s4,47
          printf("Process pid: %d, Queue_number:%d, CPU_ticks:%d\n", p->pid, p->priority, ticks);
    80002152:	00006a97          	auipc	s5,0x6
    80002156:	08ea8a93          	addi	s5,s5,142 # 800081e0 <etext+0x1e0>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000215a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    8000215e:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002162:	10079073          	csrw	sstatus,a5
    for (p = proc; p < &proc[NPROC]; p++)
    80002166:	00012497          	auipc	s1,0x12
    8000216a:	a4a48493          	addi	s1,s1,-1462 # 80013bb0 <proc>
        if (p->pid >= 4 && p->pid <= 13)
    8000216e:	4ca5                	li	s9,9
    80002170:	bf15                	j	800020a4 <scheduler+0x84>
      else if (p->state == RUNNABLE && selected_process != 0 && selected_process->priority == p->priority && p->arrival_time_in_queue < selected_process->arrival_time_in_queue)
    80002172:	2287a683          	lw	a3,552(a5)
    80002176:	2284a703          	lw	a4,552(s1)
    8000217a:	f8e6dee3          	bge	a3,a4,80002116 <scheduler+0xf6>
        selected_process = p;
    8000217e:	84be                	mv	s1,a5
    80002180:	bf59                	j	80002116 <scheduler+0xf6>
      if (selected_process->pid >= 4 && selected_process->pid <= 13)
    80002182:	588c                	lw	a1,48(s1)
    80002184:	ffc5871b          	addiw	a4,a1,-4
    80002188:	47a5                	li	a5,9
    8000218a:	02e7fb63          	bgeu	a5,a4,800021c0 <scheduler+0x1a0>
      selected_process->state = RUNNING;
    8000218e:	4791                	li	a5,4
    80002190:	cc9c                	sw	a5,24(s1)
      selected_process->remaining_ticks--;
    80002192:	2244a783          	lw	a5,548(s1)
    80002196:	37fd                	addiw	a5,a5,-1
    80002198:	22f4a223          	sw	a5,548(s1)
      selected_process->run_time_in_queue = 0;
    8000219c:	2204a623          	sw	zero,556(s1)
      selected_process->arrival_time_in_queue = ticks;
    800021a0:	000b2783          	lw	a5,0(s6)
    800021a4:	22f4a423          	sw	a5,552(s1)
      c->proc = selected_process;
    800021a8:	029bb823          	sd	s1,48(s7)
      swtch(&c->context, &selected_process->context);
    800021ac:	06048593          	addi	a1,s1,96
    800021b0:	8562                	mv	a0,s8
    800021b2:	00001097          	auipc	ra,0x1
    800021b6:	896080e7          	jalr	-1898(ra) # 80002a48 <swtch>
      c->proc = 0;
    800021ba:	020bb823          	sd	zero,48(s7)
    800021be:	b751                	j	80002142 <scheduler+0x122>
        printf("Process pid: %d, Queue_number:%d, CPU_ticks:%d\n", selected_process->pid, selected_process->priority, ticks);
    800021c0:	000b2683          	lw	a3,0(s6)
    800021c4:	2204a603          	lw	a2,544(s1)
    800021c8:	00006517          	auipc	a0,0x6
    800021cc:	01850513          	addi	a0,a0,24 # 800081e0 <etext+0x1e0>
    800021d0:	ffffe097          	auipc	ra,0xffffe
    800021d4:	3da080e7          	jalr	986(ra) # 800005aa <printf>
    800021d8:	bf5d                	j	8000218e <scheduler+0x16e>
        selected_process = p;
    800021da:	84be                	mv	s1,a5
    800021dc:	bf2d                	j	80002116 <scheduler+0xf6>
        selected_process = p;
    800021de:	84be                	mv	s1,a5
    800021e0:	bf1d                	j	80002116 <scheduler+0xf6>

00000000800021e2 <sched>:
{
    800021e2:	7179                	addi	sp,sp,-48
    800021e4:	f406                	sd	ra,40(sp)
    800021e6:	f022                	sd	s0,32(sp)
    800021e8:	ec26                	sd	s1,24(sp)
    800021ea:	e84a                	sd	s2,16(sp)
    800021ec:	e44e                	sd	s3,8(sp)
    800021ee:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    800021f0:	00000097          	auipc	ra,0x0
    800021f4:	886080e7          	jalr	-1914(ra) # 80001a76 <myproc>
    800021f8:	84aa                	mv	s1,a0
  if (!holding(&p->lock))
    800021fa:	fffff097          	auipc	ra,0xfffff
    800021fe:	9c4080e7          	jalr	-1596(ra) # 80000bbe <holding>
    80002202:	c93d                	beqz	a0,80002278 <sched+0x96>
  asm volatile("mv %0, tp" : "=r" (x) );
    80002204:	8792                	mv	a5,tp
  if (mycpu()->noff != 1)
    80002206:	2781                	sext.w	a5,a5
    80002208:	079e                	slli	a5,a5,0x7
    8000220a:	00011717          	auipc	a4,0x11
    8000220e:	57670713          	addi	a4,a4,1398 # 80013780 <pid_lock>
    80002212:	97ba                	add	a5,a5,a4
    80002214:	0a87a703          	lw	a4,168(a5)
    80002218:	4785                	li	a5,1
    8000221a:	06f71763          	bne	a4,a5,80002288 <sched+0xa6>
  if (p->state == RUNNING)
    8000221e:	4c98                	lw	a4,24(s1)
    80002220:	4791                	li	a5,4
    80002222:	06f70b63          	beq	a4,a5,80002298 <sched+0xb6>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002226:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    8000222a:	8b89                	andi	a5,a5,2
  if (intr_get())
    8000222c:	efb5                	bnez	a5,800022a8 <sched+0xc6>
  asm volatile("mv %0, tp" : "=r" (x) );
    8000222e:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80002230:	00011917          	auipc	s2,0x11
    80002234:	55090913          	addi	s2,s2,1360 # 80013780 <pid_lock>
    80002238:	2781                	sext.w	a5,a5
    8000223a:	079e                	slli	a5,a5,0x7
    8000223c:	97ca                	add	a5,a5,s2
    8000223e:	0ac7a983          	lw	s3,172(a5)
    80002242:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80002244:	2781                	sext.w	a5,a5
    80002246:	079e                	slli	a5,a5,0x7
    80002248:	00011597          	auipc	a1,0x11
    8000224c:	57058593          	addi	a1,a1,1392 # 800137b8 <cpus+0x8>
    80002250:	95be                	add	a1,a1,a5
    80002252:	06048513          	addi	a0,s1,96
    80002256:	00000097          	auipc	ra,0x0
    8000225a:	7f2080e7          	jalr	2034(ra) # 80002a48 <swtch>
    8000225e:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80002260:	2781                	sext.w	a5,a5
    80002262:	079e                	slli	a5,a5,0x7
    80002264:	993e                	add	s2,s2,a5
    80002266:	0b392623          	sw	s3,172(s2)
}
    8000226a:	70a2                	ld	ra,40(sp)
    8000226c:	7402                	ld	s0,32(sp)
    8000226e:	64e2                	ld	s1,24(sp)
    80002270:	6942                	ld	s2,16(sp)
    80002272:	69a2                	ld	s3,8(sp)
    80002274:	6145                	addi	sp,sp,48
    80002276:	8082                	ret
    panic("sched p->lock");
    80002278:	00006517          	auipc	a0,0x6
    8000227c:	fb050513          	addi	a0,a0,-80 # 80008228 <etext+0x228>
    80002280:	ffffe097          	auipc	ra,0xffffe
    80002284:	2e0080e7          	jalr	736(ra) # 80000560 <panic>
    panic("sched locks");
    80002288:	00006517          	auipc	a0,0x6
    8000228c:	fb050513          	addi	a0,a0,-80 # 80008238 <etext+0x238>
    80002290:	ffffe097          	auipc	ra,0xffffe
    80002294:	2d0080e7          	jalr	720(ra) # 80000560 <panic>
    panic("sched running");
    80002298:	00006517          	auipc	a0,0x6
    8000229c:	fb050513          	addi	a0,a0,-80 # 80008248 <etext+0x248>
    800022a0:	ffffe097          	auipc	ra,0xffffe
    800022a4:	2c0080e7          	jalr	704(ra) # 80000560 <panic>
    panic("sched interruptible");
    800022a8:	00006517          	auipc	a0,0x6
    800022ac:	fb050513          	addi	a0,a0,-80 # 80008258 <etext+0x258>
    800022b0:	ffffe097          	auipc	ra,0xffffe
    800022b4:	2b0080e7          	jalr	688(ra) # 80000560 <panic>

00000000800022b8 <yield>:
{
    800022b8:	1101                	addi	sp,sp,-32
    800022ba:	ec06                	sd	ra,24(sp)
    800022bc:	e822                	sd	s0,16(sp)
    800022be:	e426                	sd	s1,8(sp)
    800022c0:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    800022c2:	fffff097          	auipc	ra,0xfffff
    800022c6:	7b4080e7          	jalr	1972(ra) # 80001a76 <myproc>
    800022ca:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800022cc:	fffff097          	auipc	ra,0xfffff
    800022d0:	96c080e7          	jalr	-1684(ra) # 80000c38 <acquire>
  p->state = RUNNABLE;
    800022d4:	478d                	li	a5,3
    800022d6:	cc9c                	sw	a5,24(s1)
  sched();
    800022d8:	00000097          	auipc	ra,0x0
    800022dc:	f0a080e7          	jalr	-246(ra) # 800021e2 <sched>
  release(&p->lock);
    800022e0:	8526                	mv	a0,s1
    800022e2:	fffff097          	auipc	ra,0xfffff
    800022e6:	a0a080e7          	jalr	-1526(ra) # 80000cec <release>
}
    800022ea:	60e2                	ld	ra,24(sp)
    800022ec:	6442                	ld	s0,16(sp)
    800022ee:	64a2                	ld	s1,8(sp)
    800022f0:	6105                	addi	sp,sp,32
    800022f2:	8082                	ret

00000000800022f4 <sleep>:

// Atomically release lock and sleep on chan.
// Reacquires lock when awakened.
void sleep(void *chan, struct spinlock *lk)
{
    800022f4:	7179                	addi	sp,sp,-48
    800022f6:	f406                	sd	ra,40(sp)
    800022f8:	f022                	sd	s0,32(sp)
    800022fa:	ec26                	sd	s1,24(sp)
    800022fc:	e84a                	sd	s2,16(sp)
    800022fe:	e44e                	sd	s3,8(sp)
    80002300:	1800                	addi	s0,sp,48
    80002302:	89aa                	mv	s3,a0
    80002304:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002306:	fffff097          	auipc	ra,0xfffff
    8000230a:	770080e7          	jalr	1904(ra) # 80001a76 <myproc>
    8000230e:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock); // DOC: sleeplock1
    80002310:	fffff097          	auipc	ra,0xfffff
    80002314:	928080e7          	jalr	-1752(ra) # 80000c38 <acquire>
  release(lk);
    80002318:	854a                	mv	a0,s2
    8000231a:	fffff097          	auipc	ra,0xfffff
    8000231e:	9d2080e7          	jalr	-1582(ra) # 80000cec <release>

  // Go to sleep.
  p->chan = chan;
    80002322:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    80002326:	4789                	li	a5,2
    80002328:	cc9c                	sw	a5,24(s1)

  sched();
    8000232a:	00000097          	auipc	ra,0x0
    8000232e:	eb8080e7          	jalr	-328(ra) # 800021e2 <sched>

  // Tidy up.
  p->chan = 0;
    80002332:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    80002336:	8526                	mv	a0,s1
    80002338:	fffff097          	auipc	ra,0xfffff
    8000233c:	9b4080e7          	jalr	-1612(ra) # 80000cec <release>
  acquire(lk);
    80002340:	854a                	mv	a0,s2
    80002342:	fffff097          	auipc	ra,0xfffff
    80002346:	8f6080e7          	jalr	-1802(ra) # 80000c38 <acquire>
}
    8000234a:	70a2                	ld	ra,40(sp)
    8000234c:	7402                	ld	s0,32(sp)
    8000234e:	64e2                	ld	s1,24(sp)
    80002350:	6942                	ld	s2,16(sp)
    80002352:	69a2                	ld	s3,8(sp)
    80002354:	6145                	addi	sp,sp,48
    80002356:	8082                	ret

0000000080002358 <wakeup>:

// Wake up all processes sleeping on chan.
// Must be called without any p->lock.
void wakeup(void *chan)
{
    80002358:	7139                	addi	sp,sp,-64
    8000235a:	fc06                	sd	ra,56(sp)
    8000235c:	f822                	sd	s0,48(sp)
    8000235e:	f426                	sd	s1,40(sp)
    80002360:	f04a                	sd	s2,32(sp)
    80002362:	ec4e                	sd	s3,24(sp)
    80002364:	e852                	sd	s4,16(sp)
    80002366:	e456                	sd	s5,8(sp)
    80002368:	0080                	addi	s0,sp,64
    8000236a:	8a2a                	mv	s4,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++)
    8000236c:	00012497          	auipc	s1,0x12
    80002370:	84448493          	addi	s1,s1,-1980 # 80013bb0 <proc>
  {
    if (p != myproc())
    {
      acquire(&p->lock);
      if (p->state == SLEEPING && p->chan == chan)
    80002374:	4989                	li	s3,2
      {
        p->state = RUNNABLE;
    80002376:	4a8d                	li	s5,3
  for (p = proc; p < &proc[NPROC]; p++)
    80002378:	0001a917          	auipc	s2,0x1a
    8000237c:	43890913          	addi	s2,s2,1080 # 8001c7b0 <tickslock>
    80002380:	a811                	j	80002394 <wakeup+0x3c>
      }
      release(&p->lock);
    80002382:	8526                	mv	a0,s1
    80002384:	fffff097          	auipc	ra,0xfffff
    80002388:	968080e7          	jalr	-1688(ra) # 80000cec <release>
  for (p = proc; p < &proc[NPROC]; p++)
    8000238c:	23048493          	addi	s1,s1,560
    80002390:	03248663          	beq	s1,s2,800023bc <wakeup+0x64>
    if (p != myproc())
    80002394:	fffff097          	auipc	ra,0xfffff
    80002398:	6e2080e7          	jalr	1762(ra) # 80001a76 <myproc>
    8000239c:	fea488e3          	beq	s1,a0,8000238c <wakeup+0x34>
      acquire(&p->lock);
    800023a0:	8526                	mv	a0,s1
    800023a2:	fffff097          	auipc	ra,0xfffff
    800023a6:	896080e7          	jalr	-1898(ra) # 80000c38 <acquire>
      if (p->state == SLEEPING && p->chan == chan)
    800023aa:	4c9c                	lw	a5,24(s1)
    800023ac:	fd379be3          	bne	a5,s3,80002382 <wakeup+0x2a>
    800023b0:	709c                	ld	a5,32(s1)
    800023b2:	fd4798e3          	bne	a5,s4,80002382 <wakeup+0x2a>
        p->state = RUNNABLE;
    800023b6:	0154ac23          	sw	s5,24(s1)
    800023ba:	b7e1                	j	80002382 <wakeup+0x2a>
    }
  }
}
    800023bc:	70e2                	ld	ra,56(sp)
    800023be:	7442                	ld	s0,48(sp)
    800023c0:	74a2                	ld	s1,40(sp)
    800023c2:	7902                	ld	s2,32(sp)
    800023c4:	69e2                	ld	s3,24(sp)
    800023c6:	6a42                	ld	s4,16(sp)
    800023c8:	6aa2                	ld	s5,8(sp)
    800023ca:	6121                	addi	sp,sp,64
    800023cc:	8082                	ret

00000000800023ce <reparent>:
{
    800023ce:	7179                	addi	sp,sp,-48
    800023d0:	f406                	sd	ra,40(sp)
    800023d2:	f022                	sd	s0,32(sp)
    800023d4:	ec26                	sd	s1,24(sp)
    800023d6:	e84a                	sd	s2,16(sp)
    800023d8:	e44e                	sd	s3,8(sp)
    800023da:	e052                	sd	s4,0(sp)
    800023dc:	1800                	addi	s0,sp,48
    800023de:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++)
    800023e0:	00011497          	auipc	s1,0x11
    800023e4:	7d048493          	addi	s1,s1,2000 # 80013bb0 <proc>
      pp->parent = initproc;
    800023e8:	00009a17          	auipc	s4,0x9
    800023ec:	120a0a13          	addi	s4,s4,288 # 8000b508 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++)
    800023f0:	0001a997          	auipc	s3,0x1a
    800023f4:	3c098993          	addi	s3,s3,960 # 8001c7b0 <tickslock>
    800023f8:	a029                	j	80002402 <reparent+0x34>
    800023fa:	23048493          	addi	s1,s1,560
    800023fe:	01348d63          	beq	s1,s3,80002418 <reparent+0x4a>
    if (pp->parent == p)
    80002402:	7c9c                	ld	a5,56(s1)
    80002404:	ff279be3          	bne	a5,s2,800023fa <reparent+0x2c>
      pp->parent = initproc;
    80002408:	000a3503          	ld	a0,0(s4)
    8000240c:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    8000240e:	00000097          	auipc	ra,0x0
    80002412:	f4a080e7          	jalr	-182(ra) # 80002358 <wakeup>
    80002416:	b7d5                	j	800023fa <reparent+0x2c>
}
    80002418:	70a2                	ld	ra,40(sp)
    8000241a:	7402                	ld	s0,32(sp)
    8000241c:	64e2                	ld	s1,24(sp)
    8000241e:	6942                	ld	s2,16(sp)
    80002420:	69a2                	ld	s3,8(sp)
    80002422:	6a02                	ld	s4,0(sp)
    80002424:	6145                	addi	sp,sp,48
    80002426:	8082                	ret

0000000080002428 <exit>:
{
    80002428:	7179                	addi	sp,sp,-48
    8000242a:	f406                	sd	ra,40(sp)
    8000242c:	f022                	sd	s0,32(sp)
    8000242e:	ec26                	sd	s1,24(sp)
    80002430:	e84a                	sd	s2,16(sp)
    80002432:	e44e                	sd	s3,8(sp)
    80002434:	e052                	sd	s4,0(sp)
    80002436:	1800                	addi	s0,sp,48
    80002438:	89aa                	mv	s3,a0
  struct proc *p = myproc();
    8000243a:	fffff097          	auipc	ra,0xfffff
    8000243e:	63c080e7          	jalr	1596(ra) # 80001a76 <myproc>
    80002442:	892a                	mv	s2,a0
  if (p->alarm_tf)
    80002444:	20853503          	ld	a0,520(a0)
    80002448:	c509                	beqz	a0,80002452 <exit+0x2a>
    kfree(p->alarm_tf);
    8000244a:	ffffe097          	auipc	ra,0xffffe
    8000244e:	600080e7          	jalr	1536(ra) # 80000a4a <kfree>
  if (p->parent)
    80002452:	03893783          	ld	a5,56(s2)
    80002456:	c785                	beqz	a5,8000247e <exit+0x56>
    80002458:	17490613          	addi	a2,s2,372
    for (int i = 0; i < 31; i++)
    8000245c:	4701                	li	a4,0
    8000245e:	457d                	li	a0,31
      p->parent->syscall_count[i] = p->parent->syscall_count[i] + p->syscall_count[i];
    80002460:	00271693          	slli	a3,a4,0x2
    80002464:	03893783          	ld	a5,56(s2)
    80002468:	97b6                	add	a5,a5,a3
    8000246a:	1747a583          	lw	a1,372(a5)
    8000246e:	4214                	lw	a3,0(a2)
    80002470:	9ead                	addw	a3,a3,a1
    80002472:	16d7aa23          	sw	a3,372(a5)
    for (int i = 0; i < 31; i++)
    80002476:	2705                	addiw	a4,a4,1
    80002478:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    8000247a:	fea713e3          	bne	a4,a0,80002460 <exit+0x38>
  if (p == initproc)
    8000247e:	00009797          	auipc	a5,0x9
    80002482:	08a7b783          	ld	a5,138(a5) # 8000b508 <initproc>
    80002486:	0d090493          	addi	s1,s2,208
    8000248a:	15090a13          	addi	s4,s2,336
    8000248e:	01279d63          	bne	a5,s2,800024a8 <exit+0x80>
    panic("init exiting");
    80002492:	00006517          	auipc	a0,0x6
    80002496:	dde50513          	addi	a0,a0,-546 # 80008270 <etext+0x270>
    8000249a:	ffffe097          	auipc	ra,0xffffe
    8000249e:	0c6080e7          	jalr	198(ra) # 80000560 <panic>
  for (int fd = 0; fd < NOFILE; fd++)
    800024a2:	04a1                	addi	s1,s1,8
    800024a4:	01448b63          	beq	s1,s4,800024ba <exit+0x92>
    if (p->ofile[fd])
    800024a8:	6088                	ld	a0,0(s1)
    800024aa:	dd65                	beqz	a0,800024a2 <exit+0x7a>
      fileclose(f);
    800024ac:	00003097          	auipc	ra,0x3
    800024b0:	846080e7          	jalr	-1978(ra) # 80004cf2 <fileclose>
      p->ofile[fd] = 0;
    800024b4:	0004b023          	sd	zero,0(s1)
    800024b8:	b7ed                	j	800024a2 <exit+0x7a>
  begin_op();
    800024ba:	00002097          	auipc	ra,0x2
    800024be:	36e080e7          	jalr	878(ra) # 80004828 <begin_op>
  iput(p->cwd);
    800024c2:	15093503          	ld	a0,336(s2)
    800024c6:	00002097          	auipc	ra,0x2
    800024ca:	b52080e7          	jalr	-1198(ra) # 80004018 <iput>
  end_op();
    800024ce:	00002097          	auipc	ra,0x2
    800024d2:	3d4080e7          	jalr	980(ra) # 800048a2 <end_op>
  p->cwd = 0;
    800024d6:	14093823          	sd	zero,336(s2)
  acquire(&wait_lock);
    800024da:	00011497          	auipc	s1,0x11
    800024de:	2be48493          	addi	s1,s1,702 # 80013798 <wait_lock>
    800024e2:	8526                	mv	a0,s1
    800024e4:	ffffe097          	auipc	ra,0xffffe
    800024e8:	754080e7          	jalr	1876(ra) # 80000c38 <acquire>
  reparent(p);
    800024ec:	854a                	mv	a0,s2
    800024ee:	00000097          	auipc	ra,0x0
    800024f2:	ee0080e7          	jalr	-288(ra) # 800023ce <reparent>
  wakeup(p->parent);
    800024f6:	03893503          	ld	a0,56(s2)
    800024fa:	00000097          	auipc	ra,0x0
    800024fe:	e5e080e7          	jalr	-418(ra) # 80002358 <wakeup>
  acquire(&p->lock);
    80002502:	854a                	mv	a0,s2
    80002504:	ffffe097          	auipc	ra,0xffffe
    80002508:	734080e7          	jalr	1844(ra) # 80000c38 <acquire>
  p->xstate = status;
    8000250c:	03392623          	sw	s3,44(s2)
  p->state = ZOMBIE;
    80002510:	4795                	li	a5,5
    80002512:	00f92c23          	sw	a5,24(s2)
  p->etime = ticks;
    80002516:	00009797          	auipc	a5,0x9
    8000251a:	ffa7a783          	lw	a5,-6(a5) # 8000b510 <ticks>
    8000251e:	16f92823          	sw	a5,368(s2)
  release(&wait_lock);
    80002522:	8526                	mv	a0,s1
    80002524:	ffffe097          	auipc	ra,0xffffe
    80002528:	7c8080e7          	jalr	1992(ra) # 80000cec <release>
  sched();
    8000252c:	00000097          	auipc	ra,0x0
    80002530:	cb6080e7          	jalr	-842(ra) # 800021e2 <sched>
  panic("zombie exit");
    80002534:	00006517          	auipc	a0,0x6
    80002538:	d4c50513          	addi	a0,a0,-692 # 80008280 <etext+0x280>
    8000253c:	ffffe097          	auipc	ra,0xffffe
    80002540:	024080e7          	jalr	36(ra) # 80000560 <panic>

0000000080002544 <kill>:

// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int kill(int pid)
{
    80002544:	7179                	addi	sp,sp,-48
    80002546:	f406                	sd	ra,40(sp)
    80002548:	f022                	sd	s0,32(sp)
    8000254a:	ec26                	sd	s1,24(sp)
    8000254c:	e84a                	sd	s2,16(sp)
    8000254e:	e44e                	sd	s3,8(sp)
    80002550:	1800                	addi	s0,sp,48
    80002552:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++)
    80002554:	00011497          	auipc	s1,0x11
    80002558:	65c48493          	addi	s1,s1,1628 # 80013bb0 <proc>
    8000255c:	0001a997          	auipc	s3,0x1a
    80002560:	25498993          	addi	s3,s3,596 # 8001c7b0 <tickslock>
  {
    acquire(&p->lock);
    80002564:	8526                	mv	a0,s1
    80002566:	ffffe097          	auipc	ra,0xffffe
    8000256a:	6d2080e7          	jalr	1746(ra) # 80000c38 <acquire>
    if (p->pid == pid)
    8000256e:	589c                	lw	a5,48(s1)
    80002570:	01278d63          	beq	a5,s2,8000258a <kill+0x46>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002574:	8526                	mv	a0,s1
    80002576:	ffffe097          	auipc	ra,0xffffe
    8000257a:	776080e7          	jalr	1910(ra) # 80000cec <release>
  for (p = proc; p < &proc[NPROC]; p++)
    8000257e:	23048493          	addi	s1,s1,560
    80002582:	ff3491e3          	bne	s1,s3,80002564 <kill+0x20>
  }
  return -1;
    80002586:	557d                	li	a0,-1
    80002588:	a829                	j	800025a2 <kill+0x5e>
      p->killed = 1;
    8000258a:	4785                	li	a5,1
    8000258c:	d49c                	sw	a5,40(s1)
      if (p->state == SLEEPING)
    8000258e:	4c98                	lw	a4,24(s1)
    80002590:	4789                	li	a5,2
    80002592:	00f70f63          	beq	a4,a5,800025b0 <kill+0x6c>
      release(&p->lock);
    80002596:	8526                	mv	a0,s1
    80002598:	ffffe097          	auipc	ra,0xffffe
    8000259c:	754080e7          	jalr	1876(ra) # 80000cec <release>
      return 0;
    800025a0:	4501                	li	a0,0
}
    800025a2:	70a2                	ld	ra,40(sp)
    800025a4:	7402                	ld	s0,32(sp)
    800025a6:	64e2                	ld	s1,24(sp)
    800025a8:	6942                	ld	s2,16(sp)
    800025aa:	69a2                	ld	s3,8(sp)
    800025ac:	6145                	addi	sp,sp,48
    800025ae:	8082                	ret
        p->state = RUNNABLE;
    800025b0:	478d                	li	a5,3
    800025b2:	cc9c                	sw	a5,24(s1)
    800025b4:	b7cd                	j	80002596 <kill+0x52>

00000000800025b6 <setkilled>:

void setkilled(struct proc *p)
{
    800025b6:	1101                	addi	sp,sp,-32
    800025b8:	ec06                	sd	ra,24(sp)
    800025ba:	e822                	sd	s0,16(sp)
    800025bc:	e426                	sd	s1,8(sp)
    800025be:	1000                	addi	s0,sp,32
    800025c0:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800025c2:	ffffe097          	auipc	ra,0xffffe
    800025c6:	676080e7          	jalr	1654(ra) # 80000c38 <acquire>
  p->killed = 1;
    800025ca:	4785                	li	a5,1
    800025cc:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    800025ce:	8526                	mv	a0,s1
    800025d0:	ffffe097          	auipc	ra,0xffffe
    800025d4:	71c080e7          	jalr	1820(ra) # 80000cec <release>
}
    800025d8:	60e2                	ld	ra,24(sp)
    800025da:	6442                	ld	s0,16(sp)
    800025dc:	64a2                	ld	s1,8(sp)
    800025de:	6105                	addi	sp,sp,32
    800025e0:	8082                	ret

00000000800025e2 <killed>:

int killed(struct proc *p)
{
    800025e2:	1101                	addi	sp,sp,-32
    800025e4:	ec06                	sd	ra,24(sp)
    800025e6:	e822                	sd	s0,16(sp)
    800025e8:	e426                	sd	s1,8(sp)
    800025ea:	e04a                	sd	s2,0(sp)
    800025ec:	1000                	addi	s0,sp,32
    800025ee:	84aa                	mv	s1,a0
  int k;

  acquire(&p->lock);
    800025f0:	ffffe097          	auipc	ra,0xffffe
    800025f4:	648080e7          	jalr	1608(ra) # 80000c38 <acquire>
  k = p->killed;
    800025f8:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    800025fc:	8526                	mv	a0,s1
    800025fe:	ffffe097          	auipc	ra,0xffffe
    80002602:	6ee080e7          	jalr	1774(ra) # 80000cec <release>
  return k;
}
    80002606:	854a                	mv	a0,s2
    80002608:	60e2                	ld	ra,24(sp)
    8000260a:	6442                	ld	s0,16(sp)
    8000260c:	64a2                	ld	s1,8(sp)
    8000260e:	6902                	ld	s2,0(sp)
    80002610:	6105                	addi	sp,sp,32
    80002612:	8082                	ret

0000000080002614 <wait>:
{
    80002614:	715d                	addi	sp,sp,-80
    80002616:	e486                	sd	ra,72(sp)
    80002618:	e0a2                	sd	s0,64(sp)
    8000261a:	fc26                	sd	s1,56(sp)
    8000261c:	f84a                	sd	s2,48(sp)
    8000261e:	f44e                	sd	s3,40(sp)
    80002620:	f052                	sd	s4,32(sp)
    80002622:	ec56                	sd	s5,24(sp)
    80002624:	e85a                	sd	s6,16(sp)
    80002626:	e45e                	sd	s7,8(sp)
    80002628:	e062                	sd	s8,0(sp)
    8000262a:	0880                	addi	s0,sp,80
    8000262c:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    8000262e:	fffff097          	auipc	ra,0xfffff
    80002632:	448080e7          	jalr	1096(ra) # 80001a76 <myproc>
    80002636:	892a                	mv	s2,a0
  acquire(&wait_lock);
    80002638:	00011517          	auipc	a0,0x11
    8000263c:	16050513          	addi	a0,a0,352 # 80013798 <wait_lock>
    80002640:	ffffe097          	auipc	ra,0xffffe
    80002644:	5f8080e7          	jalr	1528(ra) # 80000c38 <acquire>
    havekids = 0;
    80002648:	4b81                	li	s7,0
        if (pp->state == ZOMBIE)
    8000264a:	4a15                	li	s4,5
        havekids = 1;
    8000264c:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++)
    8000264e:	0001a997          	auipc	s3,0x1a
    80002652:	16298993          	addi	s3,s3,354 # 8001c7b0 <tickslock>
    sleep(p, &wait_lock); // DOC: wait-sleep
    80002656:	00011c17          	auipc	s8,0x11
    8000265a:	142c0c13          	addi	s8,s8,322 # 80013798 <wait_lock>
    8000265e:	a0d1                	j	80002722 <wait+0x10e>
          pid = pp->pid;
    80002660:	0304a983          	lw	s3,48(s1)
          if (addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    80002664:	000b0e63          	beqz	s6,80002680 <wait+0x6c>
    80002668:	4691                	li	a3,4
    8000266a:	02c48613          	addi	a2,s1,44
    8000266e:	85da                	mv	a1,s6
    80002670:	05093503          	ld	a0,80(s2)
    80002674:	fffff097          	auipc	ra,0xfffff
    80002678:	06e080e7          	jalr	110(ra) # 800016e2 <copyout>
    8000267c:	04054163          	bltz	a0,800026be <wait+0xaa>
          freeproc(pp);
    80002680:	8526                	mv	a0,s1
    80002682:	fffff097          	auipc	ra,0xfffff
    80002686:	5a6080e7          	jalr	1446(ra) # 80001c28 <freeproc>
          release(&pp->lock);
    8000268a:	8526                	mv	a0,s1
    8000268c:	ffffe097          	auipc	ra,0xffffe
    80002690:	660080e7          	jalr	1632(ra) # 80000cec <release>
          release(&wait_lock);
    80002694:	00011517          	auipc	a0,0x11
    80002698:	10450513          	addi	a0,a0,260 # 80013798 <wait_lock>
    8000269c:	ffffe097          	auipc	ra,0xffffe
    800026a0:	650080e7          	jalr	1616(ra) # 80000cec <release>
}
    800026a4:	854e                	mv	a0,s3
    800026a6:	60a6                	ld	ra,72(sp)
    800026a8:	6406                	ld	s0,64(sp)
    800026aa:	74e2                	ld	s1,56(sp)
    800026ac:	7942                	ld	s2,48(sp)
    800026ae:	79a2                	ld	s3,40(sp)
    800026b0:	7a02                	ld	s4,32(sp)
    800026b2:	6ae2                	ld	s5,24(sp)
    800026b4:	6b42                	ld	s6,16(sp)
    800026b6:	6ba2                	ld	s7,8(sp)
    800026b8:	6c02                	ld	s8,0(sp)
    800026ba:	6161                	addi	sp,sp,80
    800026bc:	8082                	ret
            release(&pp->lock);
    800026be:	8526                	mv	a0,s1
    800026c0:	ffffe097          	auipc	ra,0xffffe
    800026c4:	62c080e7          	jalr	1580(ra) # 80000cec <release>
            release(&wait_lock);
    800026c8:	00011517          	auipc	a0,0x11
    800026cc:	0d050513          	addi	a0,a0,208 # 80013798 <wait_lock>
    800026d0:	ffffe097          	auipc	ra,0xffffe
    800026d4:	61c080e7          	jalr	1564(ra) # 80000cec <release>
            return -1;
    800026d8:	59fd                	li	s3,-1
    800026da:	b7e9                	j	800026a4 <wait+0x90>
    for (pp = proc; pp < &proc[NPROC]; pp++)
    800026dc:	23048493          	addi	s1,s1,560
    800026e0:	03348463          	beq	s1,s3,80002708 <wait+0xf4>
      if (pp->parent == p)
    800026e4:	7c9c                	ld	a5,56(s1)
    800026e6:	ff279be3          	bne	a5,s2,800026dc <wait+0xc8>
        acquire(&pp->lock);
    800026ea:	8526                	mv	a0,s1
    800026ec:	ffffe097          	auipc	ra,0xffffe
    800026f0:	54c080e7          	jalr	1356(ra) # 80000c38 <acquire>
        if (pp->state == ZOMBIE)
    800026f4:	4c9c                	lw	a5,24(s1)
    800026f6:	f74785e3          	beq	a5,s4,80002660 <wait+0x4c>
        release(&pp->lock);
    800026fa:	8526                	mv	a0,s1
    800026fc:	ffffe097          	auipc	ra,0xffffe
    80002700:	5f0080e7          	jalr	1520(ra) # 80000cec <release>
        havekids = 1;
    80002704:	8756                	mv	a4,s5
    80002706:	bfd9                	j	800026dc <wait+0xc8>
    if (!havekids || killed(p))
    80002708:	c31d                	beqz	a4,8000272e <wait+0x11a>
    8000270a:	854a                	mv	a0,s2
    8000270c:	00000097          	auipc	ra,0x0
    80002710:	ed6080e7          	jalr	-298(ra) # 800025e2 <killed>
    80002714:	ed09                	bnez	a0,8000272e <wait+0x11a>
    sleep(p, &wait_lock); // DOC: wait-sleep
    80002716:	85e2                	mv	a1,s8
    80002718:	854a                	mv	a0,s2
    8000271a:	00000097          	auipc	ra,0x0
    8000271e:	bda080e7          	jalr	-1062(ra) # 800022f4 <sleep>
    havekids = 0;
    80002722:	875e                	mv	a4,s7
    for (pp = proc; pp < &proc[NPROC]; pp++)
    80002724:	00011497          	auipc	s1,0x11
    80002728:	48c48493          	addi	s1,s1,1164 # 80013bb0 <proc>
    8000272c:	bf65                	j	800026e4 <wait+0xd0>
      release(&wait_lock);
    8000272e:	00011517          	auipc	a0,0x11
    80002732:	06a50513          	addi	a0,a0,106 # 80013798 <wait_lock>
    80002736:	ffffe097          	auipc	ra,0xffffe
    8000273a:	5b6080e7          	jalr	1462(ra) # 80000cec <release>
      return -1;
    8000273e:	59fd                	li	s3,-1
    80002740:	b795                	j	800026a4 <wait+0x90>

0000000080002742 <either_copyout>:

// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002742:	7179                	addi	sp,sp,-48
    80002744:	f406                	sd	ra,40(sp)
    80002746:	f022                	sd	s0,32(sp)
    80002748:	ec26                	sd	s1,24(sp)
    8000274a:	e84a                	sd	s2,16(sp)
    8000274c:	e44e                	sd	s3,8(sp)
    8000274e:	e052                	sd	s4,0(sp)
    80002750:	1800                	addi	s0,sp,48
    80002752:	84aa                	mv	s1,a0
    80002754:	892e                	mv	s2,a1
    80002756:	89b2                	mv	s3,a2
    80002758:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    8000275a:	fffff097          	auipc	ra,0xfffff
    8000275e:	31c080e7          	jalr	796(ra) # 80001a76 <myproc>
  if (user_dst)
    80002762:	c08d                	beqz	s1,80002784 <either_copyout+0x42>
  {
    return copyout(p->pagetable, dst, src, len);
    80002764:	86d2                	mv	a3,s4
    80002766:	864e                	mv	a2,s3
    80002768:	85ca                	mv	a1,s2
    8000276a:	6928                	ld	a0,80(a0)
    8000276c:	fffff097          	auipc	ra,0xfffff
    80002770:	f76080e7          	jalr	-138(ra) # 800016e2 <copyout>
  else
  {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80002774:	70a2                	ld	ra,40(sp)
    80002776:	7402                	ld	s0,32(sp)
    80002778:	64e2                	ld	s1,24(sp)
    8000277a:	6942                	ld	s2,16(sp)
    8000277c:	69a2                	ld	s3,8(sp)
    8000277e:	6a02                	ld	s4,0(sp)
    80002780:	6145                	addi	sp,sp,48
    80002782:	8082                	ret
    memmove((char *)dst, src, len);
    80002784:	000a061b          	sext.w	a2,s4
    80002788:	85ce                	mv	a1,s3
    8000278a:	854a                	mv	a0,s2
    8000278c:	ffffe097          	auipc	ra,0xffffe
    80002790:	604080e7          	jalr	1540(ra) # 80000d90 <memmove>
    return 0;
    80002794:	8526                	mv	a0,s1
    80002796:	bff9                	j	80002774 <either_copyout+0x32>

0000000080002798 <either_copyin>:

// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    80002798:	7179                	addi	sp,sp,-48
    8000279a:	f406                	sd	ra,40(sp)
    8000279c:	f022                	sd	s0,32(sp)
    8000279e:	ec26                	sd	s1,24(sp)
    800027a0:	e84a                	sd	s2,16(sp)
    800027a2:	e44e                	sd	s3,8(sp)
    800027a4:	e052                	sd	s4,0(sp)
    800027a6:	1800                	addi	s0,sp,48
    800027a8:	892a                	mv	s2,a0
    800027aa:	84ae                	mv	s1,a1
    800027ac:	89b2                	mv	s3,a2
    800027ae:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800027b0:	fffff097          	auipc	ra,0xfffff
    800027b4:	2c6080e7          	jalr	710(ra) # 80001a76 <myproc>
  if (user_src)
    800027b8:	c08d                	beqz	s1,800027da <either_copyin+0x42>
  {
    return copyin(p->pagetable, dst, src, len);
    800027ba:	86d2                	mv	a3,s4
    800027bc:	864e                	mv	a2,s3
    800027be:	85ca                	mv	a1,s2
    800027c0:	6928                	ld	a0,80(a0)
    800027c2:	fffff097          	auipc	ra,0xfffff
    800027c6:	fac080e7          	jalr	-84(ra) # 8000176e <copyin>
  else
  {
    memmove(dst, (char *)src, len);
    return 0;
  }
}
    800027ca:	70a2                	ld	ra,40(sp)
    800027cc:	7402                	ld	s0,32(sp)
    800027ce:	64e2                	ld	s1,24(sp)
    800027d0:	6942                	ld	s2,16(sp)
    800027d2:	69a2                	ld	s3,8(sp)
    800027d4:	6a02                	ld	s4,0(sp)
    800027d6:	6145                	addi	sp,sp,48
    800027d8:	8082                	ret
    memmove(dst, (char *)src, len);
    800027da:	000a061b          	sext.w	a2,s4
    800027de:	85ce                	mv	a1,s3
    800027e0:	854a                	mv	a0,s2
    800027e2:	ffffe097          	auipc	ra,0xffffe
    800027e6:	5ae080e7          	jalr	1454(ra) # 80000d90 <memmove>
    return 0;
    800027ea:	8526                	mv	a0,s1
    800027ec:	bff9                	j	800027ca <either_copyin+0x32>

00000000800027ee <procdump>:

// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void procdump(void)
{
    800027ee:	715d                	addi	sp,sp,-80
    800027f0:	e486                	sd	ra,72(sp)
    800027f2:	e0a2                	sd	s0,64(sp)
    800027f4:	fc26                	sd	s1,56(sp)
    800027f6:	f84a                	sd	s2,48(sp)
    800027f8:	f44e                	sd	s3,40(sp)
    800027fa:	f052                	sd	s4,32(sp)
    800027fc:	ec56                	sd	s5,24(sp)
    800027fe:	e85a                	sd	s6,16(sp)
    80002800:	e45e                	sd	s7,8(sp)
    80002802:	0880                	addi	s0,sp,80
      [RUNNING] "run   ",
      [ZOMBIE] "zombie"};
  struct proc *p;
  char *state;

  printf("\n");
    80002804:	00006517          	auipc	a0,0x6
    80002808:	80c50513          	addi	a0,a0,-2036 # 80008010 <etext+0x10>
    8000280c:	ffffe097          	auipc	ra,0xffffe
    80002810:	d9e080e7          	jalr	-610(ra) # 800005aa <printf>
  for (p = proc; p < &proc[NPROC]; p++)
    80002814:	00011497          	auipc	s1,0x11
    80002818:	4f448493          	addi	s1,s1,1268 # 80013d08 <proc+0x158>
    8000281c:	0001a917          	auipc	s2,0x1a
    80002820:	0ec90913          	addi	s2,s2,236 # 8001c908 <bcache+0x140>
  {
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002824:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    80002826:	00006997          	auipc	s3,0x6
    8000282a:	a6a98993          	addi	s3,s3,-1430 # 80008290 <etext+0x290>
    printf("%d %s %s", p->pid, state, p->name);
    8000282e:	00006a97          	auipc	s5,0x6
    80002832:	a6aa8a93          	addi	s5,s5,-1430 # 80008298 <etext+0x298>
    printf("\n");
    80002836:	00005a17          	auipc	s4,0x5
    8000283a:	7daa0a13          	addi	s4,s4,2010 # 80008010 <etext+0x10>
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000283e:	00006b97          	auipc	s7,0x6
    80002842:	00ab8b93          	addi	s7,s7,10 # 80008848 <states.0>
    80002846:	a00d                	j	80002868 <procdump+0x7a>
    printf("%d %s %s", p->pid, state, p->name);
    80002848:	ed86a583          	lw	a1,-296(a3)
    8000284c:	8556                	mv	a0,s5
    8000284e:	ffffe097          	auipc	ra,0xffffe
    80002852:	d5c080e7          	jalr	-676(ra) # 800005aa <printf>
    printf("\n");
    80002856:	8552                	mv	a0,s4
    80002858:	ffffe097          	auipc	ra,0xffffe
    8000285c:	d52080e7          	jalr	-686(ra) # 800005aa <printf>
  for (p = proc; p < &proc[NPROC]; p++)
    80002860:	23048493          	addi	s1,s1,560
    80002864:	03248263          	beq	s1,s2,80002888 <procdump+0x9a>
    if (p->state == UNUSED)
    80002868:	86a6                	mv	a3,s1
    8000286a:	ec04a783          	lw	a5,-320(s1)
    8000286e:	dbed                	beqz	a5,80002860 <procdump+0x72>
      state = "???";
    80002870:	864e                	mv	a2,s3
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002872:	fcfb6be3          	bltu	s6,a5,80002848 <procdump+0x5a>
    80002876:	02079713          	slli	a4,a5,0x20
    8000287a:	01d75793          	srli	a5,a4,0x1d
    8000287e:	97de                	add	a5,a5,s7
    80002880:	6390                	ld	a2,0(a5)
    80002882:	f279                	bnez	a2,80002848 <procdump+0x5a>
      state = "???";
    80002884:	864e                	mv	a2,s3
    80002886:	b7c9                	j	80002848 <procdump+0x5a>
  }
}
    80002888:	60a6                	ld	ra,72(sp)
    8000288a:	6406                	ld	s0,64(sp)
    8000288c:	74e2                	ld	s1,56(sp)
    8000288e:	7942                	ld	s2,48(sp)
    80002890:	79a2                	ld	s3,40(sp)
    80002892:	7a02                	ld	s4,32(sp)
    80002894:	6ae2                	ld	s5,24(sp)
    80002896:	6b42                	ld	s6,16(sp)
    80002898:	6ba2                	ld	s7,8(sp)
    8000289a:	6161                	addi	sp,sp,80
    8000289c:	8082                	ret

000000008000289e <waitx>:

// waitx
int waitx(uint64 addr, uint *wtime, uint *rtime)
{
    8000289e:	711d                	addi	sp,sp,-96
    800028a0:	ec86                	sd	ra,88(sp)
    800028a2:	e8a2                	sd	s0,80(sp)
    800028a4:	e4a6                	sd	s1,72(sp)
    800028a6:	e0ca                	sd	s2,64(sp)
    800028a8:	fc4e                	sd	s3,56(sp)
    800028aa:	f852                	sd	s4,48(sp)
    800028ac:	f456                	sd	s5,40(sp)
    800028ae:	f05a                	sd	s6,32(sp)
    800028b0:	ec5e                	sd	s7,24(sp)
    800028b2:	e862                	sd	s8,16(sp)
    800028b4:	e466                	sd	s9,8(sp)
    800028b6:	e06a                	sd	s10,0(sp)
    800028b8:	1080                	addi	s0,sp,96
    800028ba:	8b2a                	mv	s6,a0
    800028bc:	8bae                	mv	s7,a1
    800028be:	8c32                	mv	s8,a2
  struct proc *np;
  int havekids, pid;
  struct proc *p = myproc();
    800028c0:	fffff097          	auipc	ra,0xfffff
    800028c4:	1b6080e7          	jalr	438(ra) # 80001a76 <myproc>
    800028c8:	892a                	mv	s2,a0

  acquire(&wait_lock);
    800028ca:	00011517          	auipc	a0,0x11
    800028ce:	ece50513          	addi	a0,a0,-306 # 80013798 <wait_lock>
    800028d2:	ffffe097          	auipc	ra,0xffffe
    800028d6:	366080e7          	jalr	870(ra) # 80000c38 <acquire>

  for (;;)
  {
    // Scan through table looking for exited children.
    havekids = 0;
    800028da:	4c81                	li	s9,0
      {
        // make sure the child isn't still in exit() or swtch().
        acquire(&np->lock);

        havekids = 1;
        if (np->state == ZOMBIE)
    800028dc:	4a15                	li	s4,5
        havekids = 1;
    800028de:	4a85                	li	s5,1
    for (np = proc; np < &proc[NPROC]; np++)
    800028e0:	0001a997          	auipc	s3,0x1a
    800028e4:	ed098993          	addi	s3,s3,-304 # 8001c7b0 <tickslock>
      release(&wait_lock);
      return -1;
    }

    // Wait for a child to exit.
    sleep(p, &wait_lock); // DOC: wait-sleep
    800028e8:	00011d17          	auipc	s10,0x11
    800028ec:	eb0d0d13          	addi	s10,s10,-336 # 80013798 <wait_lock>
    800028f0:	a8e9                	j	800029ca <waitx+0x12c>
          pid = np->pid;
    800028f2:	0304a983          	lw	s3,48(s1)
          *rtime = np->rtime;
    800028f6:	1684a783          	lw	a5,360(s1)
    800028fa:	00fc2023          	sw	a5,0(s8)
          *wtime = np->etime - np->ctime - np->rtime;
    800028fe:	16c4a703          	lw	a4,364(s1)
    80002902:	9f3d                	addw	a4,a4,a5
    80002904:	1704a783          	lw	a5,368(s1)
    80002908:	9f99                	subw	a5,a5,a4
    8000290a:	00fba023          	sw	a5,0(s7)
          if (addr != 0 && copyout(p->pagetable, addr, (char *)&np->xstate,
    8000290e:	000b0e63          	beqz	s6,8000292a <waitx+0x8c>
    80002912:	4691                	li	a3,4
    80002914:	02c48613          	addi	a2,s1,44
    80002918:	85da                	mv	a1,s6
    8000291a:	05093503          	ld	a0,80(s2)
    8000291e:	fffff097          	auipc	ra,0xfffff
    80002922:	dc4080e7          	jalr	-572(ra) # 800016e2 <copyout>
    80002926:	04054363          	bltz	a0,8000296c <waitx+0xce>
          freeproc(np);
    8000292a:	8526                	mv	a0,s1
    8000292c:	fffff097          	auipc	ra,0xfffff
    80002930:	2fc080e7          	jalr	764(ra) # 80001c28 <freeproc>
          release(&np->lock);
    80002934:	8526                	mv	a0,s1
    80002936:	ffffe097          	auipc	ra,0xffffe
    8000293a:	3b6080e7          	jalr	950(ra) # 80000cec <release>
          release(&wait_lock);
    8000293e:	00011517          	auipc	a0,0x11
    80002942:	e5a50513          	addi	a0,a0,-422 # 80013798 <wait_lock>
    80002946:	ffffe097          	auipc	ra,0xffffe
    8000294a:	3a6080e7          	jalr	934(ra) # 80000cec <release>
  }
}
    8000294e:	854e                	mv	a0,s3
    80002950:	60e6                	ld	ra,88(sp)
    80002952:	6446                	ld	s0,80(sp)
    80002954:	64a6                	ld	s1,72(sp)
    80002956:	6906                	ld	s2,64(sp)
    80002958:	79e2                	ld	s3,56(sp)
    8000295a:	7a42                	ld	s4,48(sp)
    8000295c:	7aa2                	ld	s5,40(sp)
    8000295e:	7b02                	ld	s6,32(sp)
    80002960:	6be2                	ld	s7,24(sp)
    80002962:	6c42                	ld	s8,16(sp)
    80002964:	6ca2                	ld	s9,8(sp)
    80002966:	6d02                	ld	s10,0(sp)
    80002968:	6125                	addi	sp,sp,96
    8000296a:	8082                	ret
            release(&np->lock);
    8000296c:	8526                	mv	a0,s1
    8000296e:	ffffe097          	auipc	ra,0xffffe
    80002972:	37e080e7          	jalr	894(ra) # 80000cec <release>
            release(&wait_lock);
    80002976:	00011517          	auipc	a0,0x11
    8000297a:	e2250513          	addi	a0,a0,-478 # 80013798 <wait_lock>
    8000297e:	ffffe097          	auipc	ra,0xffffe
    80002982:	36e080e7          	jalr	878(ra) # 80000cec <release>
            return -1;
    80002986:	59fd                	li	s3,-1
    80002988:	b7d9                	j	8000294e <waitx+0xb0>
    for (np = proc; np < &proc[NPROC]; np++)
    8000298a:	23048493          	addi	s1,s1,560
    8000298e:	03348463          	beq	s1,s3,800029b6 <waitx+0x118>
      if (np->parent == p)
    80002992:	7c9c                	ld	a5,56(s1)
    80002994:	ff279be3          	bne	a5,s2,8000298a <waitx+0xec>
        acquire(&np->lock);
    80002998:	8526                	mv	a0,s1
    8000299a:	ffffe097          	auipc	ra,0xffffe
    8000299e:	29e080e7          	jalr	670(ra) # 80000c38 <acquire>
        if (np->state == ZOMBIE)
    800029a2:	4c9c                	lw	a5,24(s1)
    800029a4:	f54787e3          	beq	a5,s4,800028f2 <waitx+0x54>
        release(&np->lock);
    800029a8:	8526                	mv	a0,s1
    800029aa:	ffffe097          	auipc	ra,0xffffe
    800029ae:	342080e7          	jalr	834(ra) # 80000cec <release>
        havekids = 1;
    800029b2:	8756                	mv	a4,s5
    800029b4:	bfd9                	j	8000298a <waitx+0xec>
    if (!havekids || p->killed)
    800029b6:	c305                	beqz	a4,800029d6 <waitx+0x138>
    800029b8:	02892783          	lw	a5,40(s2)
    800029bc:	ef89                	bnez	a5,800029d6 <waitx+0x138>
    sleep(p, &wait_lock); // DOC: wait-sleep
    800029be:	85ea                	mv	a1,s10
    800029c0:	854a                	mv	a0,s2
    800029c2:	00000097          	auipc	ra,0x0
    800029c6:	932080e7          	jalr	-1742(ra) # 800022f4 <sleep>
    havekids = 0;
    800029ca:	8766                	mv	a4,s9
    for (np = proc; np < &proc[NPROC]; np++)
    800029cc:	00011497          	auipc	s1,0x11
    800029d0:	1e448493          	addi	s1,s1,484 # 80013bb0 <proc>
    800029d4:	bf7d                	j	80002992 <waitx+0xf4>
      release(&wait_lock);
    800029d6:	00011517          	auipc	a0,0x11
    800029da:	dc250513          	addi	a0,a0,-574 # 80013798 <wait_lock>
    800029de:	ffffe097          	auipc	ra,0xffffe
    800029e2:	30e080e7          	jalr	782(ra) # 80000cec <release>
      return -1;
    800029e6:	59fd                	li	s3,-1
    800029e8:	b79d                	j	8000294e <waitx+0xb0>

00000000800029ea <update_time>:

void update_time()
{
    800029ea:	7179                	addi	sp,sp,-48
    800029ec:	f406                	sd	ra,40(sp)
    800029ee:	f022                	sd	s0,32(sp)
    800029f0:	ec26                	sd	s1,24(sp)
    800029f2:	e84a                	sd	s2,16(sp)
    800029f4:	e44e                	sd	s3,8(sp)
    800029f6:	1800                	addi	s0,sp,48
  struct proc *p;
  for (p = proc; p < &proc[NPROC]; p++)
    800029f8:	00011497          	auipc	s1,0x11
    800029fc:	1b848493          	addi	s1,s1,440 # 80013bb0 <proc>
  {
    acquire(&p->lock);
    if (p->state == RUNNING)
    80002a00:	4991                	li	s3,4
  for (p = proc; p < &proc[NPROC]; p++)
    80002a02:	0001a917          	auipc	s2,0x1a
    80002a06:	dae90913          	addi	s2,s2,-594 # 8001c7b0 <tickslock>
    80002a0a:	a811                	j	80002a1e <update_time+0x34>
    {
      p->rtime++;
    }
    release(&p->lock);
    80002a0c:	8526                	mv	a0,s1
    80002a0e:	ffffe097          	auipc	ra,0xffffe
    80002a12:	2de080e7          	jalr	734(ra) # 80000cec <release>
  for (p = proc; p < &proc[NPROC]; p++)
    80002a16:	23048493          	addi	s1,s1,560
    80002a1a:	03248063          	beq	s1,s2,80002a3a <update_time+0x50>
    acquire(&p->lock);
    80002a1e:	8526                	mv	a0,s1
    80002a20:	ffffe097          	auipc	ra,0xffffe
    80002a24:	218080e7          	jalr	536(ra) # 80000c38 <acquire>
    if (p->state == RUNNING)
    80002a28:	4c9c                	lw	a5,24(s1)
    80002a2a:	ff3791e3          	bne	a5,s3,80002a0c <update_time+0x22>
      p->rtime++;
    80002a2e:	1684a783          	lw	a5,360(s1)
    80002a32:	2785                	addiw	a5,a5,1
    80002a34:	16f4a423          	sw	a5,360(s1)
    80002a38:	bfd1                	j	80002a0c <update_time+0x22>
  }
    80002a3a:	70a2                	ld	ra,40(sp)
    80002a3c:	7402                	ld	s0,32(sp)
    80002a3e:	64e2                	ld	s1,24(sp)
    80002a40:	6942                	ld	s2,16(sp)
    80002a42:	69a2                	ld	s3,8(sp)
    80002a44:	6145                	addi	sp,sp,48
    80002a46:	8082                	ret

0000000080002a48 <swtch>:
    80002a48:	00153023          	sd	ra,0(a0)
    80002a4c:	00253423          	sd	sp,8(a0)
    80002a50:	e900                	sd	s0,16(a0)
    80002a52:	ed04                	sd	s1,24(a0)
    80002a54:	03253023          	sd	s2,32(a0)
    80002a58:	03353423          	sd	s3,40(a0)
    80002a5c:	03453823          	sd	s4,48(a0)
    80002a60:	03553c23          	sd	s5,56(a0)
    80002a64:	05653023          	sd	s6,64(a0)
    80002a68:	05753423          	sd	s7,72(a0)
    80002a6c:	05853823          	sd	s8,80(a0)
    80002a70:	05953c23          	sd	s9,88(a0)
    80002a74:	07a53023          	sd	s10,96(a0)
    80002a78:	07b53423          	sd	s11,104(a0)
    80002a7c:	0005b083          	ld	ra,0(a1)
    80002a80:	0085b103          	ld	sp,8(a1)
    80002a84:	6980                	ld	s0,16(a1)
    80002a86:	6d84                	ld	s1,24(a1)
    80002a88:	0205b903          	ld	s2,32(a1)
    80002a8c:	0285b983          	ld	s3,40(a1)
    80002a90:	0305ba03          	ld	s4,48(a1)
    80002a94:	0385ba83          	ld	s5,56(a1)
    80002a98:	0405bb03          	ld	s6,64(a1)
    80002a9c:	0485bb83          	ld	s7,72(a1)
    80002aa0:	0505bc03          	ld	s8,80(a1)
    80002aa4:	0585bc83          	ld	s9,88(a1)
    80002aa8:	0605bd03          	ld	s10,96(a1)
    80002aac:	0685bd83          	ld	s11,104(a1)
    80002ab0:	8082                	ret

0000000080002ab2 <trapinit>:
void kernelvec();

extern int devintr();

void trapinit(void)
{
    80002ab2:	1141                	addi	sp,sp,-16
    80002ab4:	e406                	sd	ra,8(sp)
    80002ab6:	e022                	sd	s0,0(sp)
    80002ab8:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    80002aba:	00006597          	auipc	a1,0x6
    80002abe:	81e58593          	addi	a1,a1,-2018 # 800082d8 <etext+0x2d8>
    80002ac2:	0001a517          	auipc	a0,0x1a
    80002ac6:	cee50513          	addi	a0,a0,-786 # 8001c7b0 <tickslock>
    80002aca:	ffffe097          	auipc	ra,0xffffe
    80002ace:	0de080e7          	jalr	222(ra) # 80000ba8 <initlock>
}
    80002ad2:	60a2                	ld	ra,8(sp)
    80002ad4:	6402                	ld	s0,0(sp)
    80002ad6:	0141                	addi	sp,sp,16
    80002ad8:	8082                	ret

0000000080002ada <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void trapinithart(void)
{
    80002ada:	1141                	addi	sp,sp,-16
    80002adc:	e422                	sd	s0,8(sp)
    80002ade:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002ae0:	00004797          	auipc	a5,0x4
    80002ae4:	91078793          	addi	a5,a5,-1776 # 800063f0 <kernelvec>
    80002ae8:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80002aec:	6422                	ld	s0,8(sp)
    80002aee:	0141                	addi	sp,sp,16
    80002af0:	8082                	ret

0000000080002af2 <usertrapret>:

//
// return to user space
//
void usertrapret(void)
{
    80002af2:	1141                	addi	sp,sp,-16
    80002af4:	e406                	sd	ra,8(sp)
    80002af6:	e022                	sd	s0,0(sp)
    80002af8:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80002afa:	fffff097          	auipc	ra,0xfffff
    80002afe:	f7c080e7          	jalr	-132(ra) # 80001a76 <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002b02:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80002b06:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002b08:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(), so turn off interrupts until
  // we're back in user space, where usertrap() is correct.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80002b0c:	00004697          	auipc	a3,0x4
    80002b10:	4f468693          	addi	a3,a3,1268 # 80007000 <_trampoline>
    80002b14:	00004717          	auipc	a4,0x4
    80002b18:	4ec70713          	addi	a4,a4,1260 # 80007000 <_trampoline>
    80002b1c:	8f15                	sub	a4,a4,a3
    80002b1e:	040007b7          	lui	a5,0x4000
    80002b22:	17fd                	addi	a5,a5,-1 # 3ffffff <_entry-0x7c000001>
    80002b24:	07b2                	slli	a5,a5,0xc
    80002b26:	973e                	add	a4,a4,a5
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002b28:	10571073          	csrw	stvec,a4
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80002b2c:	6d38                	ld	a4,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    80002b2e:	18002673          	csrr	a2,satp
    80002b32:	e310                	sd	a2,0(a4)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80002b34:	6d30                	ld	a2,88(a0)
    80002b36:	6138                	ld	a4,64(a0)
    80002b38:	6585                	lui	a1,0x1
    80002b3a:	972e                	add	a4,a4,a1
    80002b3c:	e618                	sd	a4,8(a2)
  p->trapframe->kernel_trap = (uint64)usertrap;
    80002b3e:	6d38                	ld	a4,88(a0)
    80002b40:	00000617          	auipc	a2,0x0
    80002b44:	14660613          	addi	a2,a2,326 # 80002c86 <usertrap>
    80002b48:	eb10                	sd	a2,16(a4)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    80002b4a:	6d38                	ld	a4,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    80002b4c:	8612                	mv	a2,tp
    80002b4e:	f310                	sd	a2,32(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002b50:	10002773          	csrr	a4,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80002b54:	eff77713          	andi	a4,a4,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002b58:	02076713          	ori	a4,a4,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002b5c:	10071073          	csrw	sstatus,a4
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002b60:	6d38                	ld	a4,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002b62:	6f18                	ld	a4,24(a4)
    80002b64:	14171073          	csrw	sepc,a4

  // tell trampoline.S the user page table to switch to.
  uint64 satp = MAKE_SATP(p->pagetable);
    80002b68:	6928                	ld	a0,80(a0)
    80002b6a:	8131                	srli	a0,a0,0xc

  // jump to userret in trampoline.S at the top of memory, which
  // switches to the user page table, restores user registers,
  // and switches to user mode with sret.
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80002b6c:	00004717          	auipc	a4,0x4
    80002b70:	53070713          	addi	a4,a4,1328 # 8000709c <userret>
    80002b74:	8f15                	sub	a4,a4,a3
    80002b76:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80002b78:	577d                	li	a4,-1
    80002b7a:	177e                	slli	a4,a4,0x3f
    80002b7c:	8d59                	or	a0,a0,a4
    80002b7e:	9782                	jalr	a5
}
    80002b80:	60a2                	ld	ra,8(sp)
    80002b82:	6402                	ld	s0,0(sp)
    80002b84:	0141                	addi	sp,sp,16
    80002b86:	8082                	ret

0000000080002b88 <clockintr>:
  w_sepc(sepc);
  w_sstatus(sstatus);
}

void clockintr()
{
    80002b88:	1101                	addi	sp,sp,-32
    80002b8a:	ec06                	sd	ra,24(sp)
    80002b8c:	e822                	sd	s0,16(sp)
    80002b8e:	e426                	sd	s1,8(sp)
    80002b90:	e04a                	sd	s2,0(sp)
    80002b92:	1000                	addi	s0,sp,32
  acquire(&tickslock);
    80002b94:	0001a917          	auipc	s2,0x1a
    80002b98:	c1c90913          	addi	s2,s2,-996 # 8001c7b0 <tickslock>
    80002b9c:	854a                	mv	a0,s2
    80002b9e:	ffffe097          	auipc	ra,0xffffe
    80002ba2:	09a080e7          	jalr	154(ra) # 80000c38 <acquire>
  ticks++;
    80002ba6:	00009497          	auipc	s1,0x9
    80002baa:	96a48493          	addi	s1,s1,-1686 # 8000b510 <ticks>
    80002bae:	409c                	lw	a5,0(s1)
    80002bb0:	2785                	addiw	a5,a5,1
    80002bb2:	c09c                	sw	a5,0(s1)
  update_time();
    80002bb4:	00000097          	auipc	ra,0x0
    80002bb8:	e36080e7          	jalr	-458(ra) # 800029ea <update_time>
  //   // {
  //   //   p->wtime++;
  //   // }
  //   release(&p->lock);
  // }
  wakeup(&ticks);
    80002bbc:	8526                	mv	a0,s1
    80002bbe:	fffff097          	auipc	ra,0xfffff
    80002bc2:	79a080e7          	jalr	1946(ra) # 80002358 <wakeup>
  release(&tickslock);
    80002bc6:	854a                	mv	a0,s2
    80002bc8:	ffffe097          	auipc	ra,0xffffe
    80002bcc:	124080e7          	jalr	292(ra) # 80000cec <release>
}
    80002bd0:	60e2                	ld	ra,24(sp)
    80002bd2:	6442                	ld	s0,16(sp)
    80002bd4:	64a2                	ld	s1,8(sp)
    80002bd6:	6902                	ld	s2,0(sp)
    80002bd8:	6105                	addi	sp,sp,32
    80002bda:	8082                	ret

0000000080002bdc <devintr>:
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002bdc:	142027f3          	csrr	a5,scause

    return 2;
  }
  else
  {
    return 0;
    80002be0:	4501                	li	a0,0
  if ((scause & 0x8000000000000000L) &&
    80002be2:	0a07d163          	bgez	a5,80002c84 <devintr+0xa8>
{
    80002be6:	1101                	addi	sp,sp,-32
    80002be8:	ec06                	sd	ra,24(sp)
    80002bea:	e822                	sd	s0,16(sp)
    80002bec:	1000                	addi	s0,sp,32
      (scause & 0xff) == 9)
    80002bee:	0ff7f713          	zext.b	a4,a5
  if ((scause & 0x8000000000000000L) &&
    80002bf2:	46a5                	li	a3,9
    80002bf4:	00d70c63          	beq	a4,a3,80002c0c <devintr+0x30>
  else if (scause == 0x8000000000000001L)
    80002bf8:	577d                	li	a4,-1
    80002bfa:	177e                	slli	a4,a4,0x3f
    80002bfc:	0705                	addi	a4,a4,1
    return 0;
    80002bfe:	4501                	li	a0,0
  else if (scause == 0x8000000000000001L)
    80002c00:	06e78163          	beq	a5,a4,80002c62 <devintr+0x86>
  }
    80002c04:	60e2                	ld	ra,24(sp)
    80002c06:	6442                	ld	s0,16(sp)
    80002c08:	6105                	addi	sp,sp,32
    80002c0a:	8082                	ret
    80002c0c:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    80002c0e:	00004097          	auipc	ra,0x4
    80002c12:	8ee080e7          	jalr	-1810(ra) # 800064fc <plic_claim>
    80002c16:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ)
    80002c18:	47a9                	li	a5,10
    80002c1a:	00f50963          	beq	a0,a5,80002c2c <devintr+0x50>
    else if (irq == VIRTIO0_IRQ)
    80002c1e:	4785                	li	a5,1
    80002c20:	00f50b63          	beq	a0,a5,80002c36 <devintr+0x5a>
    return 1;
    80002c24:	4505                	li	a0,1
    else if (irq)
    80002c26:	ec89                	bnez	s1,80002c40 <devintr+0x64>
    80002c28:	64a2                	ld	s1,8(sp)
    80002c2a:	bfe9                	j	80002c04 <devintr+0x28>
      uartintr();
    80002c2c:	ffffe097          	auipc	ra,0xffffe
    80002c30:	dce080e7          	jalr	-562(ra) # 800009fa <uartintr>
    if (irq)
    80002c34:	a839                	j	80002c52 <devintr+0x76>
      virtio_disk_intr();
    80002c36:	00004097          	auipc	ra,0x4
    80002c3a:	df0080e7          	jalr	-528(ra) # 80006a26 <virtio_disk_intr>
    if (irq)
    80002c3e:	a811                	j	80002c52 <devintr+0x76>
      printf("unexpected interrupt irq=%d\n", irq);
    80002c40:	85a6                	mv	a1,s1
    80002c42:	00005517          	auipc	a0,0x5
    80002c46:	69e50513          	addi	a0,a0,1694 # 800082e0 <etext+0x2e0>
    80002c4a:	ffffe097          	auipc	ra,0xffffe
    80002c4e:	960080e7          	jalr	-1696(ra) # 800005aa <printf>
      plic_complete(irq);
    80002c52:	8526                	mv	a0,s1
    80002c54:	00004097          	auipc	ra,0x4
    80002c58:	8cc080e7          	jalr	-1844(ra) # 80006520 <plic_complete>
    return 1;
    80002c5c:	4505                	li	a0,1
    80002c5e:	64a2                	ld	s1,8(sp)
    80002c60:	b755                	j	80002c04 <devintr+0x28>
    if (cpuid() == 0)
    80002c62:	fffff097          	auipc	ra,0xfffff
    80002c66:	de8080e7          	jalr	-536(ra) # 80001a4a <cpuid>
    80002c6a:	c901                	beqz	a0,80002c7a <devintr+0x9e>
  asm volatile("csrr %0, sip" : "=r" (x) );
    80002c6c:	144027f3          	csrr	a5,sip
    w_sip(r_sip() & ~2);
    80002c70:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sip, %0" : : "r" (x));
    80002c72:	14479073          	csrw	sip,a5
    return 2;
    80002c76:	4509                	li	a0,2
    80002c78:	b771                	j	80002c04 <devintr+0x28>
      clockintr();
    80002c7a:	00000097          	auipc	ra,0x0
    80002c7e:	f0e080e7          	jalr	-242(ra) # 80002b88 <clockintr>
    80002c82:	b7ed                	j	80002c6c <devintr+0x90>
    80002c84:	8082                	ret

0000000080002c86 <usertrap>:
{
    80002c86:	1101                	addi	sp,sp,-32
    80002c88:	ec06                	sd	ra,24(sp)
    80002c8a:	e822                	sd	s0,16(sp)
    80002c8c:	e426                	sd	s1,8(sp)
    80002c8e:	e04a                	sd	s2,0(sp)
    80002c90:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002c92:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    80002c96:	1007f793          	andi	a5,a5,256
    80002c9a:	e3b1                	bnez	a5,80002cde <usertrap+0x58>
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002c9c:	00003797          	auipc	a5,0x3
    80002ca0:	75478793          	addi	a5,a5,1876 # 800063f0 <kernelvec>
    80002ca4:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80002ca8:	fffff097          	auipc	ra,0xfffff
    80002cac:	dce080e7          	jalr	-562(ra) # 80001a76 <myproc>
    80002cb0:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80002cb2:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002cb4:	14102773          	csrr	a4,sepc
    80002cb8:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002cba:	14202773          	csrr	a4,scause
  if (r_scause() == 8)
    80002cbe:	47a1                	li	a5,8
    80002cc0:	02f70763          	beq	a4,a5,80002cee <usertrap+0x68>
  else if ((which_dev = devintr()) != 0)
    80002cc4:	00000097          	auipc	ra,0x0
    80002cc8:	f18080e7          	jalr	-232(ra) # 80002bdc <devintr>
    80002ccc:	892a                	mv	s2,a0
    80002cce:	c92d                	beqz	a0,80002d40 <usertrap+0xba>
  if (killed(p))
    80002cd0:	8526                	mv	a0,s1
    80002cd2:	00000097          	auipc	ra,0x0
    80002cd6:	910080e7          	jalr	-1776(ra) # 800025e2 <killed>
    80002cda:	c555                	beqz	a0,80002d86 <usertrap+0x100>
    80002cdc:	a045                	j	80002d7c <usertrap+0xf6>
    panic("usertrap: not from user mode");
    80002cde:	00005517          	auipc	a0,0x5
    80002ce2:	62250513          	addi	a0,a0,1570 # 80008300 <etext+0x300>
    80002ce6:	ffffe097          	auipc	ra,0xffffe
    80002cea:	87a080e7          	jalr	-1926(ra) # 80000560 <panic>
    if (killed(p))
    80002cee:	00000097          	auipc	ra,0x0
    80002cf2:	8f4080e7          	jalr	-1804(ra) # 800025e2 <killed>
    80002cf6:	ed1d                	bnez	a0,80002d34 <usertrap+0xae>
    p->trapframe->epc += 4;
    80002cf8:	6cb8                	ld	a4,88(s1)
    80002cfa:	6f1c                	ld	a5,24(a4)
    80002cfc:	0791                	addi	a5,a5,4
    80002cfe:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002d00:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002d04:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002d08:	10079073          	csrw	sstatus,a5
    syscall();
    80002d0c:	00000097          	auipc	ra,0x0
    80002d10:	3ee080e7          	jalr	1006(ra) # 800030fa <syscall>
  if (killed(p))
    80002d14:	8526                	mv	a0,s1
    80002d16:	00000097          	auipc	ra,0x0
    80002d1a:	8cc080e7          	jalr	-1844(ra) # 800025e2 <killed>
    80002d1e:	ed31                	bnez	a0,80002d7a <usertrap+0xf4>
  usertrapret();
    80002d20:	00000097          	auipc	ra,0x0
    80002d24:	dd2080e7          	jalr	-558(ra) # 80002af2 <usertrapret>
}
    80002d28:	60e2                	ld	ra,24(sp)
    80002d2a:	6442                	ld	s0,16(sp)
    80002d2c:	64a2                	ld	s1,8(sp)
    80002d2e:	6902                	ld	s2,0(sp)
    80002d30:	6105                	addi	sp,sp,32
    80002d32:	8082                	ret
      exit(-1);
    80002d34:	557d                	li	a0,-1
    80002d36:	fffff097          	auipc	ra,0xfffff
    80002d3a:	6f2080e7          	jalr	1778(ra) # 80002428 <exit>
    80002d3e:	bf6d                	j	80002cf8 <usertrap+0x72>
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002d40:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause %p pid=%d\n", r_scause(), p->pid);
    80002d44:	5890                	lw	a2,48(s1)
    80002d46:	00005517          	auipc	a0,0x5
    80002d4a:	5da50513          	addi	a0,a0,1498 # 80008320 <etext+0x320>
    80002d4e:	ffffe097          	auipc	ra,0xffffe
    80002d52:	85c080e7          	jalr	-1956(ra) # 800005aa <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002d56:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002d5a:	14302673          	csrr	a2,stval
    printf("            sepc=%p stval=%p\n", r_sepc(), r_stval());
    80002d5e:	00005517          	auipc	a0,0x5
    80002d62:	5f250513          	addi	a0,a0,1522 # 80008350 <etext+0x350>
    80002d66:	ffffe097          	auipc	ra,0xffffe
    80002d6a:	844080e7          	jalr	-1980(ra) # 800005aa <printf>
    setkilled(p);
    80002d6e:	8526                	mv	a0,s1
    80002d70:	00000097          	auipc	ra,0x0
    80002d74:	846080e7          	jalr	-1978(ra) # 800025b6 <setkilled>
    80002d78:	bf71                	j	80002d14 <usertrap+0x8e>
  if (killed(p))
    80002d7a:	4901                	li	s2,0
    exit(-1);
    80002d7c:	557d                	li	a0,-1
    80002d7e:	fffff097          	auipc	ra,0xfffff
    80002d82:	6aa080e7          	jalr	1706(ra) # 80002428 <exit>
  if (which_dev == 2)
    80002d86:	4789                	li	a5,2
    80002d88:	f8f91ce3          	bne	s2,a5,80002d20 <usertrap+0x9a>
    if (p->remaining_ticks <= 0)
    80002d8c:	2244a703          	lw	a4,548(s1)
      for (struct proc *p_dummy = proc; p_dummy < &proc[NPROC]; p_dummy++)
    80002d90:	00011797          	auipc	a5,0x11
    80002d94:	e2078793          	addi	a5,a5,-480 # 80013bb0 <proc>
        if (p_dummy->state == RUNNABLE && p_dummy->priority < p->priority)
    80002d98:	468d                	li	a3,3
      for (struct proc *p_dummy = proc; p_dummy < &proc[NPROC]; p_dummy++)
    80002d9a:	0001a617          	auipc	a2,0x1a
    80002d9e:	a1660613          	addi	a2,a2,-1514 # 8001c7b0 <tickslock>
    if (p->remaining_ticks <= 0)
    80002da2:	06e04063          	bgtz	a4,80002e02 <usertrap+0x17c>
      if (p->priority < 3)
    80002da6:	2204a783          	lw	a5,544(s1)
    80002daa:	4709                	li	a4,2
    80002dac:	00f74d63          	blt	a4,a5,80002dc6 <usertrap+0x140>
        p->priority++;
    80002db0:	2785                	addiw	a5,a5,1
    80002db2:	0007861b          	sext.w	a2,a5
    80002db6:	22f4a023          	sw	a5,544(s1)
        if (p->pid >= 4 && p->pid <= 13)
    80002dba:	588c                	lw	a1,48(s1)
    80002dbc:	ffc5871b          	addiw	a4,a1,-4 # ffc <_entry-0x7ffff004>
    80002dc0:	47a5                	li	a5,9
    80002dc2:	00e7ff63          	bgeu	a5,a4,80002de0 <usertrap+0x15a>
      p->remaining_ticks = time_slice_for_priority(p->priority);
    80002dc6:	2204a503          	lw	a0,544(s1)
    80002dca:	fffff097          	auipc	ra,0xfffff
    80002dce:	aee080e7          	jalr	-1298(ra) # 800018b8 <time_slice_for_priority>
    80002dd2:	22a4a223          	sw	a0,548(s1)
      yield();
    80002dd6:	fffff097          	auipc	ra,0xfffff
    80002dda:	4e2080e7          	jalr	1250(ra) # 800022b8 <yield>
    80002dde:	b789                	j	80002d20 <usertrap+0x9a>
          printf("Process pid: %d, Queue_number:%d, CPU_ticks:%d\n", p->pid, p->priority, ticks);
    80002de0:	00008697          	auipc	a3,0x8
    80002de4:	7306a683          	lw	a3,1840(a3) # 8000b510 <ticks>
    80002de8:	00005517          	auipc	a0,0x5
    80002dec:	3f850513          	addi	a0,a0,1016 # 800081e0 <etext+0x1e0>
    80002df0:	ffffd097          	auipc	ra,0xffffd
    80002df4:	7ba080e7          	jalr	1978(ra) # 800005aa <printf>
    80002df8:	b7f9                	j	80002dc6 <usertrap+0x140>
      for (struct proc *p_dummy = proc; p_dummy < &proc[NPROC]; p_dummy++)
    80002dfa:	23078793          	addi	a5,a5,560
    80002dfe:	f2c781e3          	beq	a5,a2,80002d20 <usertrap+0x9a>
        if (p_dummy->state == RUNNABLE && p_dummy->priority < p->priority)
    80002e02:	4f98                	lw	a4,24(a5)
    80002e04:	fed71be3          	bne	a4,a3,80002dfa <usertrap+0x174>
    80002e08:	2207a583          	lw	a1,544(a5)
    80002e0c:	2204a703          	lw	a4,544(s1)
    80002e10:	fee5d5e3          	bge	a1,a4,80002dfa <usertrap+0x174>
          yield();
    80002e14:	fffff097          	auipc	ra,0xfffff
    80002e18:	4a4080e7          	jalr	1188(ra) # 800022b8 <yield>
          break;
    80002e1c:	b711                	j	80002d20 <usertrap+0x9a>

0000000080002e1e <kerneltrap>:
{
    80002e1e:	7179                	addi	sp,sp,-48
    80002e20:	f406                	sd	ra,40(sp)
    80002e22:	f022                	sd	s0,32(sp)
    80002e24:	ec26                	sd	s1,24(sp)
    80002e26:	e84a                	sd	s2,16(sp)
    80002e28:	e44e                	sd	s3,8(sp)
    80002e2a:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002e2c:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002e30:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002e34:	142029f3          	csrr	s3,scause
  if ((sstatus & SSTATUS_SPP) == 0)
    80002e38:	1004f793          	andi	a5,s1,256
    80002e3c:	cb85                	beqz	a5,80002e6c <kerneltrap+0x4e>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002e3e:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002e42:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    80002e44:	ef85                	bnez	a5,80002e7c <kerneltrap+0x5e>
  if ((which_dev = devintr()) == 0)
    80002e46:	00000097          	auipc	ra,0x0
    80002e4a:	d96080e7          	jalr	-618(ra) # 80002bdc <devintr>
    80002e4e:	cd1d                	beqz	a0,80002e8c <kerneltrap+0x6e>
  if (which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80002e50:	4789                	li	a5,2
    80002e52:	06f50a63          	beq	a0,a5,80002ec6 <kerneltrap+0xa8>
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002e56:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002e5a:	10049073          	csrw	sstatus,s1
}
    80002e5e:	70a2                	ld	ra,40(sp)
    80002e60:	7402                	ld	s0,32(sp)
    80002e62:	64e2                	ld	s1,24(sp)
    80002e64:	6942                	ld	s2,16(sp)
    80002e66:	69a2                	ld	s3,8(sp)
    80002e68:	6145                	addi	sp,sp,48
    80002e6a:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80002e6c:	00005517          	auipc	a0,0x5
    80002e70:	50450513          	addi	a0,a0,1284 # 80008370 <etext+0x370>
    80002e74:	ffffd097          	auipc	ra,0xffffd
    80002e78:	6ec080e7          	jalr	1772(ra) # 80000560 <panic>
    panic("kerneltrap: interrupts enabled");
    80002e7c:	00005517          	auipc	a0,0x5
    80002e80:	51c50513          	addi	a0,a0,1308 # 80008398 <etext+0x398>
    80002e84:	ffffd097          	auipc	ra,0xffffd
    80002e88:	6dc080e7          	jalr	1756(ra) # 80000560 <panic>
    printf("scause %p\n", scause);
    80002e8c:	85ce                	mv	a1,s3
    80002e8e:	00005517          	auipc	a0,0x5
    80002e92:	52a50513          	addi	a0,a0,1322 # 800083b8 <etext+0x3b8>
    80002e96:	ffffd097          	auipc	ra,0xffffd
    80002e9a:	714080e7          	jalr	1812(ra) # 800005aa <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002e9e:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002ea2:	14302673          	csrr	a2,stval
    printf("sepc=%p stval=%p\n", r_sepc(), r_stval());
    80002ea6:	00005517          	auipc	a0,0x5
    80002eaa:	52250513          	addi	a0,a0,1314 # 800083c8 <etext+0x3c8>
    80002eae:	ffffd097          	auipc	ra,0xffffd
    80002eb2:	6fc080e7          	jalr	1788(ra) # 800005aa <printf>
    panic("kerneltrap");
    80002eb6:	00005517          	auipc	a0,0x5
    80002eba:	52a50513          	addi	a0,a0,1322 # 800083e0 <etext+0x3e0>
    80002ebe:	ffffd097          	auipc	ra,0xffffd
    80002ec2:	6a2080e7          	jalr	1698(ra) # 80000560 <panic>
  if (which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80002ec6:	fffff097          	auipc	ra,0xfffff
    80002eca:	bb0080e7          	jalr	-1104(ra) # 80001a76 <myproc>
    80002ece:	d541                	beqz	a0,80002e56 <kerneltrap+0x38>
    80002ed0:	fffff097          	auipc	ra,0xfffff
    80002ed4:	ba6080e7          	jalr	-1114(ra) # 80001a76 <myproc>
    80002ed8:	4d18                	lw	a4,24(a0)
    80002eda:	4791                	li	a5,4
    80002edc:	f6f71de3          	bne	a4,a5,80002e56 <kerneltrap+0x38>
    struct proc *p = myproc();
    80002ee0:	fffff097          	auipc	ra,0xfffff
    80002ee4:	b96080e7          	jalr	-1130(ra) # 80001a76 <myproc>
    80002ee8:	89aa                	mv	s3,a0
    if (p->remaining_ticks <= 0)
    80002eea:	22452703          	lw	a4,548(a0)
      for (struct proc *p_dummy = proc; p_dummy < &proc[NPROC]; p_dummy++)
    80002eee:	00011797          	auipc	a5,0x11
    80002ef2:	cc278793          	addi	a5,a5,-830 # 80013bb0 <proc>
        if (p_dummy->state == RUNNABLE && p_dummy->priority < p->priority)
    80002ef6:	468d                	li	a3,3
      for (struct proc *p_dummy = proc; p_dummy < &proc[NPROC]; p_dummy++)
    80002ef8:	0001a617          	auipc	a2,0x1a
    80002efc:	8b860613          	addi	a2,a2,-1864 # 8001c7b0 <tickslock>
    if (p->remaining_ticks <= 0)
    80002f00:	06e04063          	bgtz	a4,80002f60 <kerneltrap+0x142>
      if (p->priority < 3)
    80002f04:	22052783          	lw	a5,544(a0)
    80002f08:	4709                	li	a4,2
    80002f0a:	00f74d63          	blt	a4,a5,80002f24 <kerneltrap+0x106>
        p->priority++;
    80002f0e:	2785                	addiw	a5,a5,1
    80002f10:	0007861b          	sext.w	a2,a5
    80002f14:	22f52023          	sw	a5,544(a0)
        if (p->pid >= 4 && p->pid <= 13)
    80002f18:	590c                	lw	a1,48(a0)
    80002f1a:	ffc5871b          	addiw	a4,a1,-4
    80002f1e:	47a5                	li	a5,9
    80002f20:	00e7ff63          	bgeu	a5,a4,80002f3e <kerneltrap+0x120>
      p->remaining_ticks = time_slice_for_priority(p->priority);
    80002f24:	2209a503          	lw	a0,544(s3)
    80002f28:	fffff097          	auipc	ra,0xfffff
    80002f2c:	990080e7          	jalr	-1648(ra) # 800018b8 <time_slice_for_priority>
    80002f30:	22a9a223          	sw	a0,548(s3)
      yield();
    80002f34:	fffff097          	auipc	ra,0xfffff
    80002f38:	384080e7          	jalr	900(ra) # 800022b8 <yield>
    80002f3c:	bf29                	j	80002e56 <kerneltrap+0x38>
          printf("Process pid: %d, Queue_number:%d, CPU_ticks:%d\n", p->pid, p->priority, ticks);
    80002f3e:	00008697          	auipc	a3,0x8
    80002f42:	5d26a683          	lw	a3,1490(a3) # 8000b510 <ticks>
    80002f46:	00005517          	auipc	a0,0x5
    80002f4a:	29a50513          	addi	a0,a0,666 # 800081e0 <etext+0x1e0>
    80002f4e:	ffffd097          	auipc	ra,0xffffd
    80002f52:	65c080e7          	jalr	1628(ra) # 800005aa <printf>
    80002f56:	b7f9                	j	80002f24 <kerneltrap+0x106>
      for (struct proc *p_dummy = proc; p_dummy < &proc[NPROC]; p_dummy++)
    80002f58:	23078793          	addi	a5,a5,560
    80002f5c:	eec78de3          	beq	a5,a2,80002e56 <kerneltrap+0x38>
        if (p_dummy->state == RUNNABLE && p_dummy->priority < p->priority)
    80002f60:	4f98                	lw	a4,24(a5)
    80002f62:	fed71be3          	bne	a4,a3,80002f58 <kerneltrap+0x13a>
    80002f66:	2207a583          	lw	a1,544(a5)
    80002f6a:	2209a703          	lw	a4,544(s3)
    80002f6e:	fee5d5e3          	bge	a1,a4,80002f58 <kerneltrap+0x13a>
          yield();
    80002f72:	fffff097          	auipc	ra,0xfffff
    80002f76:	346080e7          	jalr	838(ra) # 800022b8 <yield>
          break;
    80002f7a:	bdf1                	j	80002e56 <kerneltrap+0x38>

0000000080002f7c <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002f7c:	1101                	addi	sp,sp,-32
    80002f7e:	ec06                	sd	ra,24(sp)
    80002f80:	e822                	sd	s0,16(sp)
    80002f82:	e426                	sd	s1,8(sp)
    80002f84:	1000                	addi	s0,sp,32
    80002f86:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002f88:	fffff097          	auipc	ra,0xfffff
    80002f8c:	aee080e7          	jalr	-1298(ra) # 80001a76 <myproc>
  switch (n)
    80002f90:	4795                	li	a5,5
    80002f92:	0497e163          	bltu	a5,s1,80002fd4 <argraw+0x58>
    80002f96:	048a                	slli	s1,s1,0x2
    80002f98:	00006717          	auipc	a4,0x6
    80002f9c:	8e070713          	addi	a4,a4,-1824 # 80008878 <states.0+0x30>
    80002fa0:	94ba                	add	s1,s1,a4
    80002fa2:	409c                	lw	a5,0(s1)
    80002fa4:	97ba                	add	a5,a5,a4
    80002fa6:	8782                	jr	a5
  {
  case 0:
    return p->trapframe->a0;
    80002fa8:	6d3c                	ld	a5,88(a0)
    80002faa:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002fac:	60e2                	ld	ra,24(sp)
    80002fae:	6442                	ld	s0,16(sp)
    80002fb0:	64a2                	ld	s1,8(sp)
    80002fb2:	6105                	addi	sp,sp,32
    80002fb4:	8082                	ret
    return p->trapframe->a1;
    80002fb6:	6d3c                	ld	a5,88(a0)
    80002fb8:	7fa8                	ld	a0,120(a5)
    80002fba:	bfcd                	j	80002fac <argraw+0x30>
    return p->trapframe->a2;
    80002fbc:	6d3c                	ld	a5,88(a0)
    80002fbe:	63c8                	ld	a0,128(a5)
    80002fc0:	b7f5                	j	80002fac <argraw+0x30>
    return p->trapframe->a3;
    80002fc2:	6d3c                	ld	a5,88(a0)
    80002fc4:	67c8                	ld	a0,136(a5)
    80002fc6:	b7dd                	j	80002fac <argraw+0x30>
    return p->trapframe->a4;
    80002fc8:	6d3c                	ld	a5,88(a0)
    80002fca:	6bc8                	ld	a0,144(a5)
    80002fcc:	b7c5                	j	80002fac <argraw+0x30>
    return p->trapframe->a5;
    80002fce:	6d3c                	ld	a5,88(a0)
    80002fd0:	6fc8                	ld	a0,152(a5)
    80002fd2:	bfe9                	j	80002fac <argraw+0x30>
  panic("argraw");
    80002fd4:	00005517          	auipc	a0,0x5
    80002fd8:	41c50513          	addi	a0,a0,1052 # 800083f0 <etext+0x3f0>
    80002fdc:	ffffd097          	auipc	ra,0xffffd
    80002fe0:	584080e7          	jalr	1412(ra) # 80000560 <panic>

0000000080002fe4 <fetchaddr>:
{
    80002fe4:	1101                	addi	sp,sp,-32
    80002fe6:	ec06                	sd	ra,24(sp)
    80002fe8:	e822                	sd	s0,16(sp)
    80002fea:	e426                	sd	s1,8(sp)
    80002fec:	e04a                	sd	s2,0(sp)
    80002fee:	1000                	addi	s0,sp,32
    80002ff0:	84aa                	mv	s1,a0
    80002ff2:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002ff4:	fffff097          	auipc	ra,0xfffff
    80002ff8:	a82080e7          	jalr	-1406(ra) # 80001a76 <myproc>
  if (addr >= p->sz || addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002ffc:	653c                	ld	a5,72(a0)
    80002ffe:	02f4f863          	bgeu	s1,a5,8000302e <fetchaddr+0x4a>
    80003002:	00848713          	addi	a4,s1,8
    80003006:	02e7e663          	bltu	a5,a4,80003032 <fetchaddr+0x4e>
  if (copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    8000300a:	46a1                	li	a3,8
    8000300c:	8626                	mv	a2,s1
    8000300e:	85ca                	mv	a1,s2
    80003010:	6928                	ld	a0,80(a0)
    80003012:	ffffe097          	auipc	ra,0xffffe
    80003016:	75c080e7          	jalr	1884(ra) # 8000176e <copyin>
    8000301a:	00a03533          	snez	a0,a0
    8000301e:	40a00533          	neg	a0,a0
}
    80003022:	60e2                	ld	ra,24(sp)
    80003024:	6442                	ld	s0,16(sp)
    80003026:	64a2                	ld	s1,8(sp)
    80003028:	6902                	ld	s2,0(sp)
    8000302a:	6105                	addi	sp,sp,32
    8000302c:	8082                	ret
    return -1;
    8000302e:	557d                	li	a0,-1
    80003030:	bfcd                	j	80003022 <fetchaddr+0x3e>
    80003032:	557d                	li	a0,-1
    80003034:	b7fd                	j	80003022 <fetchaddr+0x3e>

0000000080003036 <fetchstr>:
{
    80003036:	7179                	addi	sp,sp,-48
    80003038:	f406                	sd	ra,40(sp)
    8000303a:	f022                	sd	s0,32(sp)
    8000303c:	ec26                	sd	s1,24(sp)
    8000303e:	e84a                	sd	s2,16(sp)
    80003040:	e44e                	sd	s3,8(sp)
    80003042:	1800                	addi	s0,sp,48
    80003044:	892a                	mv	s2,a0
    80003046:	84ae                	mv	s1,a1
    80003048:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    8000304a:	fffff097          	auipc	ra,0xfffff
    8000304e:	a2c080e7          	jalr	-1492(ra) # 80001a76 <myproc>
  if (copyinstr(p->pagetable, buf, addr, max) < 0)
    80003052:	86ce                	mv	a3,s3
    80003054:	864a                	mv	a2,s2
    80003056:	85a6                	mv	a1,s1
    80003058:	6928                	ld	a0,80(a0)
    8000305a:	ffffe097          	auipc	ra,0xffffe
    8000305e:	7a2080e7          	jalr	1954(ra) # 800017fc <copyinstr>
    80003062:	00054e63          	bltz	a0,8000307e <fetchstr+0x48>
  return strlen(buf);
    80003066:	8526                	mv	a0,s1
    80003068:	ffffe097          	auipc	ra,0xffffe
    8000306c:	e40080e7          	jalr	-448(ra) # 80000ea8 <strlen>
}
    80003070:	70a2                	ld	ra,40(sp)
    80003072:	7402                	ld	s0,32(sp)
    80003074:	64e2                	ld	s1,24(sp)
    80003076:	6942                	ld	s2,16(sp)
    80003078:	69a2                	ld	s3,8(sp)
    8000307a:	6145                	addi	sp,sp,48
    8000307c:	8082                	ret
    return -1;
    8000307e:	557d                	li	a0,-1
    80003080:	bfc5                	j	80003070 <fetchstr+0x3a>

0000000080003082 <argint>:

// Fetch the nth 32-bit system call argument.
void argint(int n, int *ip)
{
    80003082:	1101                	addi	sp,sp,-32
    80003084:	ec06                	sd	ra,24(sp)
    80003086:	e822                	sd	s0,16(sp)
    80003088:	e426                	sd	s1,8(sp)
    8000308a:	1000                	addi	s0,sp,32
    8000308c:	84ae                	mv	s1,a1
  *ip = argraw(n);
    8000308e:	00000097          	auipc	ra,0x0
    80003092:	eee080e7          	jalr	-274(ra) # 80002f7c <argraw>
    80003096:	c088                	sw	a0,0(s1)
}
    80003098:	60e2                	ld	ra,24(sp)
    8000309a:	6442                	ld	s0,16(sp)
    8000309c:	64a2                	ld	s1,8(sp)
    8000309e:	6105                	addi	sp,sp,32
    800030a0:	8082                	ret

00000000800030a2 <argaddr>:

// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void argaddr(int n, uint64 *ip)
{
    800030a2:	1101                	addi	sp,sp,-32
    800030a4:	ec06                	sd	ra,24(sp)
    800030a6:	e822                	sd	s0,16(sp)
    800030a8:	e426                	sd	s1,8(sp)
    800030aa:	1000                	addi	s0,sp,32
    800030ac:	84ae                	mv	s1,a1
  *ip = argraw(n);
    800030ae:	00000097          	auipc	ra,0x0
    800030b2:	ece080e7          	jalr	-306(ra) # 80002f7c <argraw>
    800030b6:	e088                	sd	a0,0(s1)
}
    800030b8:	60e2                	ld	ra,24(sp)
    800030ba:	6442                	ld	s0,16(sp)
    800030bc:	64a2                	ld	s1,8(sp)
    800030be:	6105                	addi	sp,sp,32
    800030c0:	8082                	ret

00000000800030c2 <argstr>:

// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int argstr(int n, char *buf, int max)
{
    800030c2:	7179                	addi	sp,sp,-48
    800030c4:	f406                	sd	ra,40(sp)
    800030c6:	f022                	sd	s0,32(sp)
    800030c8:	ec26                	sd	s1,24(sp)
    800030ca:	e84a                	sd	s2,16(sp)
    800030cc:	1800                	addi	s0,sp,48
    800030ce:	84ae                	mv	s1,a1
    800030d0:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    800030d2:	fd840593          	addi	a1,s0,-40
    800030d6:	00000097          	auipc	ra,0x0
    800030da:	fcc080e7          	jalr	-52(ra) # 800030a2 <argaddr>
  return fetchstr(addr, buf, max);
    800030de:	864a                	mv	a2,s2
    800030e0:	85a6                	mv	a1,s1
    800030e2:	fd843503          	ld	a0,-40(s0)
    800030e6:	00000097          	auipc	ra,0x0
    800030ea:	f50080e7          	jalr	-176(ra) # 80003036 <fetchstr>
}
    800030ee:	70a2                	ld	ra,40(sp)
    800030f0:	7402                	ld	s0,32(sp)
    800030f2:	64e2                	ld	s1,24(sp)
    800030f4:	6942                	ld	s2,16(sp)
    800030f6:	6145                	addi	sp,sp,48
    800030f8:	8082                	ret

00000000800030fa <syscall>:
    [SYS_sigreturn] sys_sigreturn,
    [SYS_settickets] sys_settickets,
};

void syscall(void)
{
    800030fa:	1101                	addi	sp,sp,-32
    800030fc:	ec06                	sd	ra,24(sp)
    800030fe:	e822                	sd	s0,16(sp)
    80003100:	e426                	sd	s1,8(sp)
    80003102:	e04a                	sd	s2,0(sp)
    80003104:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80003106:	fffff097          	auipc	ra,0xfffff
    8000310a:	970080e7          	jalr	-1680(ra) # 80001a76 <myproc>
    8000310e:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80003110:	05853903          	ld	s2,88(a0)
    80003114:	0a893783          	ld	a5,168(s2)
    80003118:	0007869b          	sext.w	a3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num])
    8000311c:	37fd                	addiw	a5,a5,-1
    8000311e:	4765                	li	a4,25
    80003120:	02f76763          	bltu	a4,a5,8000314e <syscall+0x54>
    80003124:	00369713          	slli	a4,a3,0x3
    80003128:	00005797          	auipc	a5,0x5
    8000312c:	76878793          	addi	a5,a5,1896 # 80008890 <syscalls>
    80003130:	97ba                	add	a5,a5,a4
    80003132:	6398                	ld	a4,0(a5)
    80003134:	cf09                	beqz	a4,8000314e <syscall+0x54>
  {
    p->syscall_count[num-1]++;
    80003136:	068a                	slli	a3,a3,0x2
    80003138:	00d504b3          	add	s1,a0,a3
    8000313c:	1704a783          	lw	a5,368(s1)
    80003140:	2785                	addiw	a5,a5,1
    80003142:	16f4a823          	sw	a5,368(s1)
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80003146:	9702                	jalr	a4
    80003148:	06a93823          	sd	a0,112(s2)
    8000314c:	a839                	j	8000316a <syscall+0x70>
  }
  else
  {
    printf("%d %s: unknown sys call %d\n",
    8000314e:	15848613          	addi	a2,s1,344
    80003152:	588c                	lw	a1,48(s1)
    80003154:	00005517          	auipc	a0,0x5
    80003158:	2a450513          	addi	a0,a0,676 # 800083f8 <etext+0x3f8>
    8000315c:	ffffd097          	auipc	ra,0xffffd
    80003160:	44e080e7          	jalr	1102(ra) # 800005aa <printf>
           p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80003164:	6cbc                	ld	a5,88(s1)
    80003166:	577d                	li	a4,-1
    80003168:	fbb8                	sd	a4,112(a5)
  }
}
    8000316a:	60e2                	ld	ra,24(sp)
    8000316c:	6442                	ld	s0,16(sp)
    8000316e:	64a2                	ld	s1,8(sp)
    80003170:	6902                	ld	s2,0(sp)
    80003172:	6105                	addi	sp,sp,32
    80003174:	8082                	ret

0000000080003176 <sys_exit>:

uint64 total_calls = -2;

uint64
sys_exit(void)
{
    80003176:	1101                	addi	sp,sp,-32
    80003178:	ec06                	sd	ra,24(sp)
    8000317a:	e822                	sd	s0,16(sp)
    8000317c:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    8000317e:	fec40593          	addi	a1,s0,-20
    80003182:	4501                	li	a0,0
    80003184:	00000097          	auipc	ra,0x0
    80003188:	efe080e7          	jalr	-258(ra) # 80003082 <argint>
  exit(n);
    8000318c:	fec42503          	lw	a0,-20(s0)
    80003190:	fffff097          	auipc	ra,0xfffff
    80003194:	298080e7          	jalr	664(ra) # 80002428 <exit>
  return 0; // not reached
}
    80003198:	4501                	li	a0,0
    8000319a:	60e2                	ld	ra,24(sp)
    8000319c:	6442                	ld	s0,16(sp)
    8000319e:	6105                	addi	sp,sp,32
    800031a0:	8082                	ret

00000000800031a2 <sys_getpid>:

uint64
sys_getpid(void)
{
    800031a2:	1141                	addi	sp,sp,-16
    800031a4:	e406                	sd	ra,8(sp)
    800031a6:	e022                	sd	s0,0(sp)
    800031a8:	0800                	addi	s0,sp,16
  return myproc()->pid;
    800031aa:	fffff097          	auipc	ra,0xfffff
    800031ae:	8cc080e7          	jalr	-1844(ra) # 80001a76 <myproc>
}
    800031b2:	5908                	lw	a0,48(a0)
    800031b4:	60a2                	ld	ra,8(sp)
    800031b6:	6402                	ld	s0,0(sp)
    800031b8:	0141                	addi	sp,sp,16
    800031ba:	8082                	ret

00000000800031bc <sys_fork>:

uint64
sys_fork(void)
{
    800031bc:	1141                	addi	sp,sp,-16
    800031be:	e406                	sd	ra,8(sp)
    800031c0:	e022                	sd	s0,0(sp)
    800031c2:	0800                	addi	s0,sp,16
  return fork();
    800031c4:	fffff097          	auipc	ra,0xfffff
    800031c8:	cde080e7          	jalr	-802(ra) # 80001ea2 <fork>
}
    800031cc:	60a2                	ld	ra,8(sp)
    800031ce:	6402                	ld	s0,0(sp)
    800031d0:	0141                	addi	sp,sp,16
    800031d2:	8082                	ret

00000000800031d4 <sys_wait>:

uint64
sys_wait(void)
{
    800031d4:	1101                	addi	sp,sp,-32
    800031d6:	ec06                	sd	ra,24(sp)
    800031d8:	e822                	sd	s0,16(sp)
    800031da:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    800031dc:	fe840593          	addi	a1,s0,-24
    800031e0:	4501                	li	a0,0
    800031e2:	00000097          	auipc	ra,0x0
    800031e6:	ec0080e7          	jalr	-320(ra) # 800030a2 <argaddr>
  return wait(p);
    800031ea:	fe843503          	ld	a0,-24(s0)
    800031ee:	fffff097          	auipc	ra,0xfffff
    800031f2:	426080e7          	jalr	1062(ra) # 80002614 <wait>
}
    800031f6:	60e2                	ld	ra,24(sp)
    800031f8:	6442                	ld	s0,16(sp)
    800031fa:	6105                	addi	sp,sp,32
    800031fc:	8082                	ret

00000000800031fe <sys_sbrk>:

uint64
sys_sbrk(void)
{
    800031fe:	7179                	addi	sp,sp,-48
    80003200:	f406                	sd	ra,40(sp)
    80003202:	f022                	sd	s0,32(sp)
    80003204:	ec26                	sd	s1,24(sp)
    80003206:	1800                	addi	s0,sp,48
  uint64 addr;
  int n;

  argint(0, &n);
    80003208:	fdc40593          	addi	a1,s0,-36
    8000320c:	4501                	li	a0,0
    8000320e:	00000097          	auipc	ra,0x0
    80003212:	e74080e7          	jalr	-396(ra) # 80003082 <argint>
  addr = myproc()->sz;
    80003216:	fffff097          	auipc	ra,0xfffff
    8000321a:	860080e7          	jalr	-1952(ra) # 80001a76 <myproc>
    8000321e:	6524                	ld	s1,72(a0)
  if (growproc(n) < 0)
    80003220:	fdc42503          	lw	a0,-36(s0)
    80003224:	fffff097          	auipc	ra,0xfffff
    80003228:	c22080e7          	jalr	-990(ra) # 80001e46 <growproc>
    8000322c:	00054863          	bltz	a0,8000323c <sys_sbrk+0x3e>
    return -1;
  return addr;
}
    80003230:	8526                	mv	a0,s1
    80003232:	70a2                	ld	ra,40(sp)
    80003234:	7402                	ld	s0,32(sp)
    80003236:	64e2                	ld	s1,24(sp)
    80003238:	6145                	addi	sp,sp,48
    8000323a:	8082                	ret
    return -1;
    8000323c:	54fd                	li	s1,-1
    8000323e:	bfcd                	j	80003230 <sys_sbrk+0x32>

0000000080003240 <sys_sleep>:

uint64
sys_sleep(void)
{
    80003240:	7139                	addi	sp,sp,-64
    80003242:	fc06                	sd	ra,56(sp)
    80003244:	f822                	sd	s0,48(sp)
    80003246:	f04a                	sd	s2,32(sp)
    80003248:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    8000324a:	fcc40593          	addi	a1,s0,-52
    8000324e:	4501                	li	a0,0
    80003250:	00000097          	auipc	ra,0x0
    80003254:	e32080e7          	jalr	-462(ra) # 80003082 <argint>
  acquire(&tickslock);
    80003258:	00019517          	auipc	a0,0x19
    8000325c:	55850513          	addi	a0,a0,1368 # 8001c7b0 <tickslock>
    80003260:	ffffe097          	auipc	ra,0xffffe
    80003264:	9d8080e7          	jalr	-1576(ra) # 80000c38 <acquire>
  ticks0 = ticks;
    80003268:	00008917          	auipc	s2,0x8
    8000326c:	2a892903          	lw	s2,680(s2) # 8000b510 <ticks>
  while (ticks - ticks0 < n)
    80003270:	fcc42783          	lw	a5,-52(s0)
    80003274:	c3b9                	beqz	a5,800032ba <sys_sleep+0x7a>
    80003276:	f426                	sd	s1,40(sp)
    80003278:	ec4e                	sd	s3,24(sp)
    if (killed(myproc()))
    {
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    8000327a:	00019997          	auipc	s3,0x19
    8000327e:	53698993          	addi	s3,s3,1334 # 8001c7b0 <tickslock>
    80003282:	00008497          	auipc	s1,0x8
    80003286:	28e48493          	addi	s1,s1,654 # 8000b510 <ticks>
    if (killed(myproc()))
    8000328a:	ffffe097          	auipc	ra,0xffffe
    8000328e:	7ec080e7          	jalr	2028(ra) # 80001a76 <myproc>
    80003292:	fffff097          	auipc	ra,0xfffff
    80003296:	350080e7          	jalr	848(ra) # 800025e2 <killed>
    8000329a:	ed15                	bnez	a0,800032d6 <sys_sleep+0x96>
    sleep(&ticks, &tickslock);
    8000329c:	85ce                	mv	a1,s3
    8000329e:	8526                	mv	a0,s1
    800032a0:	fffff097          	auipc	ra,0xfffff
    800032a4:	054080e7          	jalr	84(ra) # 800022f4 <sleep>
  while (ticks - ticks0 < n)
    800032a8:	409c                	lw	a5,0(s1)
    800032aa:	412787bb          	subw	a5,a5,s2
    800032ae:	fcc42703          	lw	a4,-52(s0)
    800032b2:	fce7ece3          	bltu	a5,a4,8000328a <sys_sleep+0x4a>
    800032b6:	74a2                	ld	s1,40(sp)
    800032b8:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    800032ba:	00019517          	auipc	a0,0x19
    800032be:	4f650513          	addi	a0,a0,1270 # 8001c7b0 <tickslock>
    800032c2:	ffffe097          	auipc	ra,0xffffe
    800032c6:	a2a080e7          	jalr	-1494(ra) # 80000cec <release>
  return 0;
    800032ca:	4501                	li	a0,0
}
    800032cc:	70e2                	ld	ra,56(sp)
    800032ce:	7442                	ld	s0,48(sp)
    800032d0:	7902                	ld	s2,32(sp)
    800032d2:	6121                	addi	sp,sp,64
    800032d4:	8082                	ret
      release(&tickslock);
    800032d6:	00019517          	auipc	a0,0x19
    800032da:	4da50513          	addi	a0,a0,1242 # 8001c7b0 <tickslock>
    800032de:	ffffe097          	auipc	ra,0xffffe
    800032e2:	a0e080e7          	jalr	-1522(ra) # 80000cec <release>
      return -1;
    800032e6:	557d                	li	a0,-1
    800032e8:	74a2                	ld	s1,40(sp)
    800032ea:	69e2                	ld	s3,24(sp)
    800032ec:	b7c5                	j	800032cc <sys_sleep+0x8c>

00000000800032ee <sys_kill>:

uint64
sys_kill(void)
{
    800032ee:	1101                	addi	sp,sp,-32
    800032f0:	ec06                	sd	ra,24(sp)
    800032f2:	e822                	sd	s0,16(sp)
    800032f4:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    800032f6:	fec40593          	addi	a1,s0,-20
    800032fa:	4501                	li	a0,0
    800032fc:	00000097          	auipc	ra,0x0
    80003300:	d86080e7          	jalr	-634(ra) # 80003082 <argint>
  return kill(pid);
    80003304:	fec42503          	lw	a0,-20(s0)
    80003308:	fffff097          	auipc	ra,0xfffff
    8000330c:	23c080e7          	jalr	572(ra) # 80002544 <kill>
}
    80003310:	60e2                	ld	ra,24(sp)
    80003312:	6442                	ld	s0,16(sp)
    80003314:	6105                	addi	sp,sp,32
    80003316:	8082                	ret

0000000080003318 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80003318:	1101                	addi	sp,sp,-32
    8000331a:	ec06                	sd	ra,24(sp)
    8000331c:	e822                	sd	s0,16(sp)
    8000331e:	e426                	sd	s1,8(sp)
    80003320:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80003322:	00019517          	auipc	a0,0x19
    80003326:	48e50513          	addi	a0,a0,1166 # 8001c7b0 <tickslock>
    8000332a:	ffffe097          	auipc	ra,0xffffe
    8000332e:	90e080e7          	jalr	-1778(ra) # 80000c38 <acquire>
  xticks = ticks;
    80003332:	00008497          	auipc	s1,0x8
    80003336:	1de4a483          	lw	s1,478(s1) # 8000b510 <ticks>
  release(&tickslock);
    8000333a:	00019517          	auipc	a0,0x19
    8000333e:	47650513          	addi	a0,a0,1142 # 8001c7b0 <tickslock>
    80003342:	ffffe097          	auipc	ra,0xffffe
    80003346:	9aa080e7          	jalr	-1622(ra) # 80000cec <release>
  return xticks;
}
    8000334a:	02049513          	slli	a0,s1,0x20
    8000334e:	9101                	srli	a0,a0,0x20
    80003350:	60e2                	ld	ra,24(sp)
    80003352:	6442                	ld	s0,16(sp)
    80003354:	64a2                	ld	s1,8(sp)
    80003356:	6105                	addi	sp,sp,32
    80003358:	8082                	ret

000000008000335a <sys_waitx>:

uint64
sys_waitx(void)
{
    8000335a:	7139                	addi	sp,sp,-64
    8000335c:	fc06                	sd	ra,56(sp)
    8000335e:	f822                	sd	s0,48(sp)
    80003360:	f426                	sd	s1,40(sp)
    80003362:	f04a                	sd	s2,32(sp)
    80003364:	0080                	addi	s0,sp,64
  uint64 addr, addr1, addr2;
  uint wtime, rtime;
  argaddr(0, &addr);
    80003366:	fd840593          	addi	a1,s0,-40
    8000336a:	4501                	li	a0,0
    8000336c:	00000097          	auipc	ra,0x0
    80003370:	d36080e7          	jalr	-714(ra) # 800030a2 <argaddr>
  argaddr(1, &addr1); // user virtual memory
    80003374:	fd040593          	addi	a1,s0,-48
    80003378:	4505                	li	a0,1
    8000337a:	00000097          	auipc	ra,0x0
    8000337e:	d28080e7          	jalr	-728(ra) # 800030a2 <argaddr>
  argaddr(2, &addr2);
    80003382:	fc840593          	addi	a1,s0,-56
    80003386:	4509                	li	a0,2
    80003388:	00000097          	auipc	ra,0x0
    8000338c:	d1a080e7          	jalr	-742(ra) # 800030a2 <argaddr>
  int ret = waitx(addr, &wtime, &rtime);
    80003390:	fc040613          	addi	a2,s0,-64
    80003394:	fc440593          	addi	a1,s0,-60
    80003398:	fd843503          	ld	a0,-40(s0)
    8000339c:	fffff097          	auipc	ra,0xfffff
    800033a0:	502080e7          	jalr	1282(ra) # 8000289e <waitx>
    800033a4:	892a                	mv	s2,a0
  struct proc *p = myproc();
    800033a6:	ffffe097          	auipc	ra,0xffffe
    800033aa:	6d0080e7          	jalr	1744(ra) # 80001a76 <myproc>
    800033ae:	84aa                	mv	s1,a0
  if (copyout(p->pagetable, addr1, (char *)&wtime, sizeof(int)) < 0)
    800033b0:	4691                	li	a3,4
    800033b2:	fc440613          	addi	a2,s0,-60
    800033b6:	fd043583          	ld	a1,-48(s0)
    800033ba:	6928                	ld	a0,80(a0)
    800033bc:	ffffe097          	auipc	ra,0xffffe
    800033c0:	326080e7          	jalr	806(ra) # 800016e2 <copyout>
    return -1;
    800033c4:	57fd                	li	a5,-1
  if (copyout(p->pagetable, addr1, (char *)&wtime, sizeof(int)) < 0)
    800033c6:	00054f63          	bltz	a0,800033e4 <sys_waitx+0x8a>
  if (copyout(p->pagetable, addr2, (char *)&rtime, sizeof(int)) < 0)
    800033ca:	4691                	li	a3,4
    800033cc:	fc040613          	addi	a2,s0,-64
    800033d0:	fc843583          	ld	a1,-56(s0)
    800033d4:	68a8                	ld	a0,80(s1)
    800033d6:	ffffe097          	auipc	ra,0xffffe
    800033da:	30c080e7          	jalr	780(ra) # 800016e2 <copyout>
    800033de:	00054a63          	bltz	a0,800033f2 <sys_waitx+0x98>
    return -1;
  return ret;
    800033e2:	87ca                	mv	a5,s2
}
    800033e4:	853e                	mv	a0,a5
    800033e6:	70e2                	ld	ra,56(sp)
    800033e8:	7442                	ld	s0,48(sp)
    800033ea:	74a2                	ld	s1,40(sp)
    800033ec:	7902                	ld	s2,32(sp)
    800033ee:	6121                	addi	sp,sp,64
    800033f0:	8082                	ret
    return -1;
    800033f2:	57fd                	li	a5,-1
    800033f4:	bfc5                	j	800033e4 <sys_waitx+0x8a>

00000000800033f6 <sys_getsyscount>:

uint64
sys_getsyscount(void)
{
    800033f6:	7115                	addi	sp,sp,-224
    800033f8:	ed86                	sd	ra,216(sp)
    800033fa:	e9a2                	sd	s0,208(sp)
    800033fc:	e5a6                	sd	s1,200(sp)
    800033fe:	e1ca                	sd	s2,192(sp)
    80003400:	1180                	addi	s0,sp,224
  struct proc *p = myproc();
    80003402:	ffffe097          	auipc	ra,0xffffe
    80003406:	674080e7          	jalr	1652(ra) # 80001a76 <myproc>
    8000340a:	84aa                	mv	s1,a0

  char *syscall_names[] = {"fork", "exit", "wait", "pipe", "read", "kill", "exec", "fstat", "chdir", "dup", "getpid", "sbrk", "sleep", "uptime", "open", "write", "mknod", "unlink", "link", "mkdir", "close", "waitx", "getsyscount"};
    8000340c:	00005797          	auipc	a5,0x5
    80003410:	55c78793          	addi	a5,a5,1372 # 80008968 <syscalls+0xd8>
    80003414:	f2840713          	addi	a4,s0,-216
    80003418:	00005817          	auipc	a6,0x5
    8000341c:	5f080813          	addi	a6,a6,1520 # 80008a08 <syscalls+0x178>
    80003420:	6388                	ld	a0,0(a5)
    80003422:	678c                	ld	a1,8(a5)
    80003424:	6b90                	ld	a2,16(a5)
    80003426:	6f94                	ld	a3,24(a5)
    80003428:	e308                	sd	a0,0(a4)
    8000342a:	e70c                	sd	a1,8(a4)
    8000342c:	eb10                	sd	a2,16(a4)
    8000342e:	ef14                	sd	a3,24(a4)
    80003430:	02078793          	addi	a5,a5,32
    80003434:	02070713          	addi	a4,a4,32
    80003438:	ff0794e3          	bne	a5,a6,80003420 <sys_getsyscount+0x2a>
    8000343c:	6390                	ld	a2,0(a5)
    8000343e:	6794                	ld	a3,8(a5)
    80003440:	6b9c                	ld	a5,16(a5)
    80003442:	e310                	sd	a2,0(a4)
    80003444:	e714                	sd	a3,8(a4)
    80003446:	eb1c                	sd	a5,16(a4)
  int mask;
  argint(0, &mask);
    80003448:	f2440593          	addi	a1,s0,-220
    8000344c:	4501                	li	a0,0
    8000344e:	00000097          	auipc	ra,0x0
    80003452:	c34080e7          	jalr	-972(ra) # 80003082 <argint>
  int num_syscalls = -1;
  while (mask > 1)
    80003456:	f2442783          	lw	a5,-220(s0)
    8000345a:	4705                	li	a4,1
    8000345c:	04f75a63          	bge	a4,a5,800034b0 <sys_getsyscount+0xba>
  int num_syscalls = -1;
    80003460:	577d                	li	a4,-1
  while (mask > 1)
    80003462:	4685                	li	a3,1
  {
    num_syscalls++;
    80003464:	2705                	addiw	a4,a4,1
    mask >>= 1;
    80003466:	4017d79b          	sraiw	a5,a5,0x1
  while (mask > 1)
    8000346a:	fef6cde3          	blt	a3,a5,80003464 <sys_getsyscount+0x6e>
    8000346e:	4785                	li	a5,1
    80003470:	f2f42223          	sw	a5,-220(s0)
  }
  int count = 0;
  count += p->syscall_count[num_syscalls];
    80003474:	05c70793          	addi	a5,a4,92
    80003478:	078a                	slli	a5,a5,0x2
    8000347a:	97a6                	add	a5,a5,s1
    8000347c:	0047a903          	lw	s2,4(a5)

  printf("PID %d called %s %d times.\n", p->pid, syscall_names[num_syscalls], count);
    80003480:	070e                	slli	a4,a4,0x3
    80003482:	fe070793          	addi	a5,a4,-32
    80003486:	00878733          	add	a4,a5,s0
    8000348a:	86ca                	mv	a3,s2
    8000348c:	f4873603          	ld	a2,-184(a4)
    80003490:	588c                	lw	a1,48(s1)
    80003492:	00005517          	auipc	a0,0x5
    80003496:	f8650513          	addi	a0,a0,-122 # 80008418 <etext+0x418>
    8000349a:	ffffd097          	auipc	ra,0xffffd
    8000349e:	110080e7          	jalr	272(ra) # 800005aa <printf>
  return count;
}
    800034a2:	854a                	mv	a0,s2
    800034a4:	60ee                	ld	ra,216(sp)
    800034a6:	644e                	ld	s0,208(sp)
    800034a8:	64ae                	ld	s1,200(sp)
    800034aa:	690e                	ld	s2,192(sp)
    800034ac:	612d                	addi	sp,sp,224
    800034ae:	8082                	ret
  int num_syscalls = -1;
    800034b0:	577d                	li	a4,-1
    800034b2:	b7c9                	j	80003474 <sys_getsyscount+0x7e>

00000000800034b4 <sys_sigalarm>:

typedef void (*sig_handler_t)(void);

uint64
sys_sigalarm(void)
{
    800034b4:	7179                	addi	sp,sp,-48
    800034b6:	f406                	sd	ra,40(sp)
    800034b8:	f022                	sd	s0,32(sp)
    800034ba:	ec26                	sd	s1,24(sp)
    800034bc:	1800                	addi	s0,sp,48
  int interval;
  // sig_handler_t handler; // obtained from the user program thru common interface using argint and argptr
  struct proc *p = myproc();
    800034be:	ffffe097          	auipc	ra,0xffffe
    800034c2:	5b8080e7          	jalr	1464(ra) # 80001a76 <myproc>
    800034c6:	84aa                	mv	s1,a0

  argint(0, &interval);
    800034c8:	fdc40593          	addi	a1,s0,-36
    800034cc:	4501                	li	a0,0
    800034ce:	00000097          	auipc	ra,0x0
    800034d2:	bb4080e7          	jalr	-1100(ra) # 80003082 <argint>
  uint64 handler_addr;
  argaddr(1, &handler_addr);
    800034d6:	fd040593          	addi	a1,s0,-48
    800034da:	4505                	li	a0,1
    800034dc:	00000097          	auipc	ra,0x0
    800034e0:	bc6080e7          	jalr	-1082(ra) # 800030a2 <argaddr>
  printf("%p\n", (void *)handler_addr);
    800034e4:	fd043583          	ld	a1,-48(s0)
    800034e8:	00005517          	auipc	a0,0x5
    800034ec:	f5050513          	addi	a0,a0,-176 # 80008438 <etext+0x438>
    800034f0:	ffffd097          	auipc	ra,0xffffd
    800034f4:	0ba080e7          	jalr	186(ra) # 800005aa <printf>

  p->alarm_interval = interval;
    800034f8:	fdc42783          	lw	a5,-36(s0)
    800034fc:	1ef4aa23          	sw	a5,500(s1)
  p->alarm_handler = (void*)handler_addr;
    80003500:	fd043783          	ld	a5,-48(s0)
    80003504:	1ef4bc23          	sd	a5,504(s1)
  p->check_if_in_alarm=1;
    80003508:	4785                	li	a5,1
    8000350a:	20f4a223          	sw	a5,516(s1)
  return 0;
}
    8000350e:	4501                	li	a0,0
    80003510:	70a2                	ld	ra,40(sp)
    80003512:	7402                	ld	s0,32(sp)
    80003514:	64e2                	ld	s1,24(sp)
    80003516:	6145                	addi	sp,sp,48
    80003518:	8082                	ret

000000008000351a <sys_sigreturn>:

uint64
sys_sigreturn(void)
{
    8000351a:	1101                	addi	sp,sp,-32
    8000351c:	ec06                	sd	ra,24(sp)
    8000351e:	e822                	sd	s0,16(sp)
    80003520:	e426                	sd	s1,8(sp)
    80003522:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80003524:	ffffe097          	auipc	ra,0xffffe
    80003528:	552080e7          	jalr	1362(ra) # 80001a76 <myproc>
    8000352c:	84aa                	mv	s1,a0
  
  memmove(p->trapframe, p->alarm_tf, sizeof(struct trapframe)); // trapframe=current_trap_frame and alarm_tf->trapframe saved before alarm handler was called
    8000352e:	12000613          	li	a2,288
    80003532:	20853583          	ld	a1,520(a0)
    80003536:	6d28                	ld	a0,88(a0)
    80003538:	ffffe097          	auipc	ra,0xffffe
    8000353c:	858080e7          	jalr	-1960(ra) # 80000d90 <memmove>
  p->check_if_in_alarm = 0;                                      // Reset alarm state
    80003540:	2004a223          	sw	zero,516(s1)
  kfree(p->alarm_tf);
    80003544:	2084b503          	ld	a0,520(s1)
    80003548:	ffffd097          	auipc	ra,0xffffd
    8000354c:	502080e7          	jalr	1282(ra) # 80000a4a <kfree>
  return p->trapframe->a0;
    80003550:	6cbc                	ld	a5,88(s1)
}
    80003552:	7ba8                	ld	a0,112(a5)
    80003554:	60e2                	ld	ra,24(sp)
    80003556:	6442                	ld	s0,16(sp)
    80003558:	64a2                	ld	s1,8(sp)
    8000355a:	6105                	addi	sp,sp,32
    8000355c:	8082                	ret

000000008000355e <sys_settickets>:

uint64
sys_settickets(void)
{
    8000355e:	1101                	addi	sp,sp,-32
    80003560:	ec06                	sd	ra,24(sp)
    80003562:	e822                	sd	s0,16(sp)
    80003564:	1000                	addi	s0,sp,32
  int n;
  argint(0,&n);
    80003566:	fec40593          	addi	a1,s0,-20
    8000356a:	4501                	li	a0,0
    8000356c:	00000097          	auipc	ra,0x0
    80003570:	b16080e7          	jalr	-1258(ra) # 80003082 <argint>
  if(n<1)
    80003574:	fec42783          	lw	a5,-20(s0)
  {
    return -1;
    80003578:	557d                	li	a0,-1
  if(n<1)
    8000357a:	00f05b63          	blez	a5,80003590 <sys_settickets+0x32>
  }
  struct proc*p=myproc();
    8000357e:	ffffe097          	auipc	ra,0xffffe
    80003582:	4f8080e7          	jalr	1272(ra) # 80001a76 <myproc>
  p->tickets=n;
    80003586:	fec42783          	lw	a5,-20(s0)
    8000358a:	20f52823          	sw	a5,528(a0)
  return 0;
    8000358e:	4501                	li	a0,0
    80003590:	60e2                	ld	ra,24(sp)
    80003592:	6442                	ld	s0,16(sp)
    80003594:	6105                	addi	sp,sp,32
    80003596:	8082                	ret

0000000080003598 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80003598:	7179                	addi	sp,sp,-48
    8000359a:	f406                	sd	ra,40(sp)
    8000359c:	f022                	sd	s0,32(sp)
    8000359e:	ec26                	sd	s1,24(sp)
    800035a0:	e84a                	sd	s2,16(sp)
    800035a2:	e44e                	sd	s3,8(sp)
    800035a4:	e052                	sd	s4,0(sp)
    800035a6:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    800035a8:	00005597          	auipc	a1,0x5
    800035ac:	f5058593          	addi	a1,a1,-176 # 800084f8 <etext+0x4f8>
    800035b0:	00019517          	auipc	a0,0x19
    800035b4:	21850513          	addi	a0,a0,536 # 8001c7c8 <bcache>
    800035b8:	ffffd097          	auipc	ra,0xffffd
    800035bc:	5f0080e7          	jalr	1520(ra) # 80000ba8 <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    800035c0:	00021797          	auipc	a5,0x21
    800035c4:	20878793          	addi	a5,a5,520 # 800247c8 <bcache+0x8000>
    800035c8:	00021717          	auipc	a4,0x21
    800035cc:	46870713          	addi	a4,a4,1128 # 80024a30 <bcache+0x8268>
    800035d0:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    800035d4:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    800035d8:	00019497          	auipc	s1,0x19
    800035dc:	20848493          	addi	s1,s1,520 # 8001c7e0 <bcache+0x18>
    b->next = bcache.head.next;
    800035e0:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    800035e2:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    800035e4:	00005a17          	auipc	s4,0x5
    800035e8:	f1ca0a13          	addi	s4,s4,-228 # 80008500 <etext+0x500>
    b->next = bcache.head.next;
    800035ec:	2b893783          	ld	a5,696(s2)
    800035f0:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    800035f2:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    800035f6:	85d2                	mv	a1,s4
    800035f8:	01048513          	addi	a0,s1,16
    800035fc:	00001097          	auipc	ra,0x1
    80003600:	4e8080e7          	jalr	1256(ra) # 80004ae4 <initsleeplock>
    bcache.head.next->prev = b;
    80003604:	2b893783          	ld	a5,696(s2)
    80003608:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    8000360a:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    8000360e:	45848493          	addi	s1,s1,1112
    80003612:	fd349de3          	bne	s1,s3,800035ec <binit+0x54>
  }
}
    80003616:	70a2                	ld	ra,40(sp)
    80003618:	7402                	ld	s0,32(sp)
    8000361a:	64e2                	ld	s1,24(sp)
    8000361c:	6942                	ld	s2,16(sp)
    8000361e:	69a2                	ld	s3,8(sp)
    80003620:	6a02                	ld	s4,0(sp)
    80003622:	6145                	addi	sp,sp,48
    80003624:	8082                	ret

0000000080003626 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80003626:	7179                	addi	sp,sp,-48
    80003628:	f406                	sd	ra,40(sp)
    8000362a:	f022                	sd	s0,32(sp)
    8000362c:	ec26                	sd	s1,24(sp)
    8000362e:	e84a                	sd	s2,16(sp)
    80003630:	e44e                	sd	s3,8(sp)
    80003632:	1800                	addi	s0,sp,48
    80003634:	892a                	mv	s2,a0
    80003636:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80003638:	00019517          	auipc	a0,0x19
    8000363c:	19050513          	addi	a0,a0,400 # 8001c7c8 <bcache>
    80003640:	ffffd097          	auipc	ra,0xffffd
    80003644:	5f8080e7          	jalr	1528(ra) # 80000c38 <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80003648:	00021497          	auipc	s1,0x21
    8000364c:	4384b483          	ld	s1,1080(s1) # 80024a80 <bcache+0x82b8>
    80003650:	00021797          	auipc	a5,0x21
    80003654:	3e078793          	addi	a5,a5,992 # 80024a30 <bcache+0x8268>
    80003658:	02f48f63          	beq	s1,a5,80003696 <bread+0x70>
    8000365c:	873e                	mv	a4,a5
    8000365e:	a021                	j	80003666 <bread+0x40>
    80003660:	68a4                	ld	s1,80(s1)
    80003662:	02e48a63          	beq	s1,a4,80003696 <bread+0x70>
    if(b->dev == dev && b->blockno == blockno){
    80003666:	449c                	lw	a5,8(s1)
    80003668:	ff279ce3          	bne	a5,s2,80003660 <bread+0x3a>
    8000366c:	44dc                	lw	a5,12(s1)
    8000366e:	ff3799e3          	bne	a5,s3,80003660 <bread+0x3a>
      b->refcnt++;
    80003672:	40bc                	lw	a5,64(s1)
    80003674:	2785                	addiw	a5,a5,1
    80003676:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80003678:	00019517          	auipc	a0,0x19
    8000367c:	15050513          	addi	a0,a0,336 # 8001c7c8 <bcache>
    80003680:	ffffd097          	auipc	ra,0xffffd
    80003684:	66c080e7          	jalr	1644(ra) # 80000cec <release>
      acquiresleep(&b->lock);
    80003688:	01048513          	addi	a0,s1,16
    8000368c:	00001097          	auipc	ra,0x1
    80003690:	492080e7          	jalr	1170(ra) # 80004b1e <acquiresleep>
      return b;
    80003694:	a8b9                	j	800036f2 <bread+0xcc>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80003696:	00021497          	auipc	s1,0x21
    8000369a:	3e24b483          	ld	s1,994(s1) # 80024a78 <bcache+0x82b0>
    8000369e:	00021797          	auipc	a5,0x21
    800036a2:	39278793          	addi	a5,a5,914 # 80024a30 <bcache+0x8268>
    800036a6:	00f48863          	beq	s1,a5,800036b6 <bread+0x90>
    800036aa:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    800036ac:	40bc                	lw	a5,64(s1)
    800036ae:	cf81                	beqz	a5,800036c6 <bread+0xa0>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    800036b0:	64a4                	ld	s1,72(s1)
    800036b2:	fee49de3          	bne	s1,a4,800036ac <bread+0x86>
  panic("bget: no buffers");
    800036b6:	00005517          	auipc	a0,0x5
    800036ba:	e5250513          	addi	a0,a0,-430 # 80008508 <etext+0x508>
    800036be:	ffffd097          	auipc	ra,0xffffd
    800036c2:	ea2080e7          	jalr	-350(ra) # 80000560 <panic>
      b->dev = dev;
    800036c6:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    800036ca:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    800036ce:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    800036d2:	4785                	li	a5,1
    800036d4:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    800036d6:	00019517          	auipc	a0,0x19
    800036da:	0f250513          	addi	a0,a0,242 # 8001c7c8 <bcache>
    800036de:	ffffd097          	auipc	ra,0xffffd
    800036e2:	60e080e7          	jalr	1550(ra) # 80000cec <release>
      acquiresleep(&b->lock);
    800036e6:	01048513          	addi	a0,s1,16
    800036ea:	00001097          	auipc	ra,0x1
    800036ee:	434080e7          	jalr	1076(ra) # 80004b1e <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    800036f2:	409c                	lw	a5,0(s1)
    800036f4:	cb89                	beqz	a5,80003706 <bread+0xe0>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    800036f6:	8526                	mv	a0,s1
    800036f8:	70a2                	ld	ra,40(sp)
    800036fa:	7402                	ld	s0,32(sp)
    800036fc:	64e2                	ld	s1,24(sp)
    800036fe:	6942                	ld	s2,16(sp)
    80003700:	69a2                	ld	s3,8(sp)
    80003702:	6145                	addi	sp,sp,48
    80003704:	8082                	ret
    virtio_disk_rw(b, 0);
    80003706:	4581                	li	a1,0
    80003708:	8526                	mv	a0,s1
    8000370a:	00003097          	auipc	ra,0x3
    8000370e:	0ee080e7          	jalr	238(ra) # 800067f8 <virtio_disk_rw>
    b->valid = 1;
    80003712:	4785                	li	a5,1
    80003714:	c09c                	sw	a5,0(s1)
  return b;
    80003716:	b7c5                	j	800036f6 <bread+0xd0>

0000000080003718 <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80003718:	1101                	addi	sp,sp,-32
    8000371a:	ec06                	sd	ra,24(sp)
    8000371c:	e822                	sd	s0,16(sp)
    8000371e:	e426                	sd	s1,8(sp)
    80003720:	1000                	addi	s0,sp,32
    80003722:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80003724:	0541                	addi	a0,a0,16
    80003726:	00001097          	auipc	ra,0x1
    8000372a:	492080e7          	jalr	1170(ra) # 80004bb8 <holdingsleep>
    8000372e:	cd01                	beqz	a0,80003746 <bwrite+0x2e>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80003730:	4585                	li	a1,1
    80003732:	8526                	mv	a0,s1
    80003734:	00003097          	auipc	ra,0x3
    80003738:	0c4080e7          	jalr	196(ra) # 800067f8 <virtio_disk_rw>
}
    8000373c:	60e2                	ld	ra,24(sp)
    8000373e:	6442                	ld	s0,16(sp)
    80003740:	64a2                	ld	s1,8(sp)
    80003742:	6105                	addi	sp,sp,32
    80003744:	8082                	ret
    panic("bwrite");
    80003746:	00005517          	auipc	a0,0x5
    8000374a:	dda50513          	addi	a0,a0,-550 # 80008520 <etext+0x520>
    8000374e:	ffffd097          	auipc	ra,0xffffd
    80003752:	e12080e7          	jalr	-494(ra) # 80000560 <panic>

0000000080003756 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80003756:	1101                	addi	sp,sp,-32
    80003758:	ec06                	sd	ra,24(sp)
    8000375a:	e822                	sd	s0,16(sp)
    8000375c:	e426                	sd	s1,8(sp)
    8000375e:	e04a                	sd	s2,0(sp)
    80003760:	1000                	addi	s0,sp,32
    80003762:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80003764:	01050913          	addi	s2,a0,16
    80003768:	854a                	mv	a0,s2
    8000376a:	00001097          	auipc	ra,0x1
    8000376e:	44e080e7          	jalr	1102(ra) # 80004bb8 <holdingsleep>
    80003772:	c925                	beqz	a0,800037e2 <brelse+0x8c>
    panic("brelse");

  releasesleep(&b->lock);
    80003774:	854a                	mv	a0,s2
    80003776:	00001097          	auipc	ra,0x1
    8000377a:	3fe080e7          	jalr	1022(ra) # 80004b74 <releasesleep>

  acquire(&bcache.lock);
    8000377e:	00019517          	auipc	a0,0x19
    80003782:	04a50513          	addi	a0,a0,74 # 8001c7c8 <bcache>
    80003786:	ffffd097          	auipc	ra,0xffffd
    8000378a:	4b2080e7          	jalr	1202(ra) # 80000c38 <acquire>
  b->refcnt--;
    8000378e:	40bc                	lw	a5,64(s1)
    80003790:	37fd                	addiw	a5,a5,-1
    80003792:	0007871b          	sext.w	a4,a5
    80003796:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80003798:	e71d                	bnez	a4,800037c6 <brelse+0x70>
    // no one is waiting for it.
    b->next->prev = b->prev;
    8000379a:	68b8                	ld	a4,80(s1)
    8000379c:	64bc                	ld	a5,72(s1)
    8000379e:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    800037a0:	68b8                	ld	a4,80(s1)
    800037a2:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    800037a4:	00021797          	auipc	a5,0x21
    800037a8:	02478793          	addi	a5,a5,36 # 800247c8 <bcache+0x8000>
    800037ac:	2b87b703          	ld	a4,696(a5)
    800037b0:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    800037b2:	00021717          	auipc	a4,0x21
    800037b6:	27e70713          	addi	a4,a4,638 # 80024a30 <bcache+0x8268>
    800037ba:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    800037bc:	2b87b703          	ld	a4,696(a5)
    800037c0:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    800037c2:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    800037c6:	00019517          	auipc	a0,0x19
    800037ca:	00250513          	addi	a0,a0,2 # 8001c7c8 <bcache>
    800037ce:	ffffd097          	auipc	ra,0xffffd
    800037d2:	51e080e7          	jalr	1310(ra) # 80000cec <release>
}
    800037d6:	60e2                	ld	ra,24(sp)
    800037d8:	6442                	ld	s0,16(sp)
    800037da:	64a2                	ld	s1,8(sp)
    800037dc:	6902                	ld	s2,0(sp)
    800037de:	6105                	addi	sp,sp,32
    800037e0:	8082                	ret
    panic("brelse");
    800037e2:	00005517          	auipc	a0,0x5
    800037e6:	d4650513          	addi	a0,a0,-698 # 80008528 <etext+0x528>
    800037ea:	ffffd097          	auipc	ra,0xffffd
    800037ee:	d76080e7          	jalr	-650(ra) # 80000560 <panic>

00000000800037f2 <bpin>:

void
bpin(struct buf *b) {
    800037f2:	1101                	addi	sp,sp,-32
    800037f4:	ec06                	sd	ra,24(sp)
    800037f6:	e822                	sd	s0,16(sp)
    800037f8:	e426                	sd	s1,8(sp)
    800037fa:	1000                	addi	s0,sp,32
    800037fc:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800037fe:	00019517          	auipc	a0,0x19
    80003802:	fca50513          	addi	a0,a0,-54 # 8001c7c8 <bcache>
    80003806:	ffffd097          	auipc	ra,0xffffd
    8000380a:	432080e7          	jalr	1074(ra) # 80000c38 <acquire>
  b->refcnt++;
    8000380e:	40bc                	lw	a5,64(s1)
    80003810:	2785                	addiw	a5,a5,1
    80003812:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003814:	00019517          	auipc	a0,0x19
    80003818:	fb450513          	addi	a0,a0,-76 # 8001c7c8 <bcache>
    8000381c:	ffffd097          	auipc	ra,0xffffd
    80003820:	4d0080e7          	jalr	1232(ra) # 80000cec <release>
}
    80003824:	60e2                	ld	ra,24(sp)
    80003826:	6442                	ld	s0,16(sp)
    80003828:	64a2                	ld	s1,8(sp)
    8000382a:	6105                	addi	sp,sp,32
    8000382c:	8082                	ret

000000008000382e <bunpin>:

void
bunpin(struct buf *b) {
    8000382e:	1101                	addi	sp,sp,-32
    80003830:	ec06                	sd	ra,24(sp)
    80003832:	e822                	sd	s0,16(sp)
    80003834:	e426                	sd	s1,8(sp)
    80003836:	1000                	addi	s0,sp,32
    80003838:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    8000383a:	00019517          	auipc	a0,0x19
    8000383e:	f8e50513          	addi	a0,a0,-114 # 8001c7c8 <bcache>
    80003842:	ffffd097          	auipc	ra,0xffffd
    80003846:	3f6080e7          	jalr	1014(ra) # 80000c38 <acquire>
  b->refcnt--;
    8000384a:	40bc                	lw	a5,64(s1)
    8000384c:	37fd                	addiw	a5,a5,-1
    8000384e:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003850:	00019517          	auipc	a0,0x19
    80003854:	f7850513          	addi	a0,a0,-136 # 8001c7c8 <bcache>
    80003858:	ffffd097          	auipc	ra,0xffffd
    8000385c:	494080e7          	jalr	1172(ra) # 80000cec <release>
}
    80003860:	60e2                	ld	ra,24(sp)
    80003862:	6442                	ld	s0,16(sp)
    80003864:	64a2                	ld	s1,8(sp)
    80003866:	6105                	addi	sp,sp,32
    80003868:	8082                	ret

000000008000386a <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    8000386a:	1101                	addi	sp,sp,-32
    8000386c:	ec06                	sd	ra,24(sp)
    8000386e:	e822                	sd	s0,16(sp)
    80003870:	e426                	sd	s1,8(sp)
    80003872:	e04a                	sd	s2,0(sp)
    80003874:	1000                	addi	s0,sp,32
    80003876:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80003878:	00d5d59b          	srliw	a1,a1,0xd
    8000387c:	00021797          	auipc	a5,0x21
    80003880:	6287a783          	lw	a5,1576(a5) # 80024ea4 <sb+0x1c>
    80003884:	9dbd                	addw	a1,a1,a5
    80003886:	00000097          	auipc	ra,0x0
    8000388a:	da0080e7          	jalr	-608(ra) # 80003626 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    8000388e:	0074f713          	andi	a4,s1,7
    80003892:	4785                	li	a5,1
    80003894:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    80003898:	14ce                	slli	s1,s1,0x33
    8000389a:	90d9                	srli	s1,s1,0x36
    8000389c:	00950733          	add	a4,a0,s1
    800038a0:	05874703          	lbu	a4,88(a4)
    800038a4:	00e7f6b3          	and	a3,a5,a4
    800038a8:	c69d                	beqz	a3,800038d6 <bfree+0x6c>
    800038aa:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    800038ac:	94aa                	add	s1,s1,a0
    800038ae:	fff7c793          	not	a5,a5
    800038b2:	8f7d                	and	a4,a4,a5
    800038b4:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    800038b8:	00001097          	auipc	ra,0x1
    800038bc:	148080e7          	jalr	328(ra) # 80004a00 <log_write>
  brelse(bp);
    800038c0:	854a                	mv	a0,s2
    800038c2:	00000097          	auipc	ra,0x0
    800038c6:	e94080e7          	jalr	-364(ra) # 80003756 <brelse>
}
    800038ca:	60e2                	ld	ra,24(sp)
    800038cc:	6442                	ld	s0,16(sp)
    800038ce:	64a2                	ld	s1,8(sp)
    800038d0:	6902                	ld	s2,0(sp)
    800038d2:	6105                	addi	sp,sp,32
    800038d4:	8082                	ret
    panic("freeing free block");
    800038d6:	00005517          	auipc	a0,0x5
    800038da:	c5a50513          	addi	a0,a0,-934 # 80008530 <etext+0x530>
    800038de:	ffffd097          	auipc	ra,0xffffd
    800038e2:	c82080e7          	jalr	-894(ra) # 80000560 <panic>

00000000800038e6 <balloc>:
{
    800038e6:	711d                	addi	sp,sp,-96
    800038e8:	ec86                	sd	ra,88(sp)
    800038ea:	e8a2                	sd	s0,80(sp)
    800038ec:	e4a6                	sd	s1,72(sp)
    800038ee:	1080                	addi	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    800038f0:	00021797          	auipc	a5,0x21
    800038f4:	59c7a783          	lw	a5,1436(a5) # 80024e8c <sb+0x4>
    800038f8:	10078f63          	beqz	a5,80003a16 <balloc+0x130>
    800038fc:	e0ca                	sd	s2,64(sp)
    800038fe:	fc4e                	sd	s3,56(sp)
    80003900:	f852                	sd	s4,48(sp)
    80003902:	f456                	sd	s5,40(sp)
    80003904:	f05a                	sd	s6,32(sp)
    80003906:	ec5e                	sd	s7,24(sp)
    80003908:	e862                	sd	s8,16(sp)
    8000390a:	e466                	sd	s9,8(sp)
    8000390c:	8baa                	mv	s7,a0
    8000390e:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80003910:	00021b17          	auipc	s6,0x21
    80003914:	578b0b13          	addi	s6,s6,1400 # 80024e88 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003918:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    8000391a:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000391c:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    8000391e:	6c89                	lui	s9,0x2
    80003920:	a061                	j	800039a8 <balloc+0xc2>
        bp->data[bi/8] |= m;  // Mark block in use.
    80003922:	97ca                	add	a5,a5,s2
    80003924:	8e55                	or	a2,a2,a3
    80003926:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    8000392a:	854a                	mv	a0,s2
    8000392c:	00001097          	auipc	ra,0x1
    80003930:	0d4080e7          	jalr	212(ra) # 80004a00 <log_write>
        brelse(bp);
    80003934:	854a                	mv	a0,s2
    80003936:	00000097          	auipc	ra,0x0
    8000393a:	e20080e7          	jalr	-480(ra) # 80003756 <brelse>
  bp = bread(dev, bno);
    8000393e:	85a6                	mv	a1,s1
    80003940:	855e                	mv	a0,s7
    80003942:	00000097          	auipc	ra,0x0
    80003946:	ce4080e7          	jalr	-796(ra) # 80003626 <bread>
    8000394a:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    8000394c:	40000613          	li	a2,1024
    80003950:	4581                	li	a1,0
    80003952:	05850513          	addi	a0,a0,88
    80003956:	ffffd097          	auipc	ra,0xffffd
    8000395a:	3de080e7          	jalr	990(ra) # 80000d34 <memset>
  log_write(bp);
    8000395e:	854a                	mv	a0,s2
    80003960:	00001097          	auipc	ra,0x1
    80003964:	0a0080e7          	jalr	160(ra) # 80004a00 <log_write>
  brelse(bp);
    80003968:	854a                	mv	a0,s2
    8000396a:	00000097          	auipc	ra,0x0
    8000396e:	dec080e7          	jalr	-532(ra) # 80003756 <brelse>
}
    80003972:	6906                	ld	s2,64(sp)
    80003974:	79e2                	ld	s3,56(sp)
    80003976:	7a42                	ld	s4,48(sp)
    80003978:	7aa2                	ld	s5,40(sp)
    8000397a:	7b02                	ld	s6,32(sp)
    8000397c:	6be2                	ld	s7,24(sp)
    8000397e:	6c42                	ld	s8,16(sp)
    80003980:	6ca2                	ld	s9,8(sp)
}
    80003982:	8526                	mv	a0,s1
    80003984:	60e6                	ld	ra,88(sp)
    80003986:	6446                	ld	s0,80(sp)
    80003988:	64a6                	ld	s1,72(sp)
    8000398a:	6125                	addi	sp,sp,96
    8000398c:	8082                	ret
    brelse(bp);
    8000398e:	854a                	mv	a0,s2
    80003990:	00000097          	auipc	ra,0x0
    80003994:	dc6080e7          	jalr	-570(ra) # 80003756 <brelse>
  for(b = 0; b < sb.size; b += BPB){
    80003998:	015c87bb          	addw	a5,s9,s5
    8000399c:	00078a9b          	sext.w	s5,a5
    800039a0:	004b2703          	lw	a4,4(s6)
    800039a4:	06eaf163          	bgeu	s5,a4,80003a06 <balloc+0x120>
    bp = bread(dev, BBLOCK(b, sb));
    800039a8:	41fad79b          	sraiw	a5,s5,0x1f
    800039ac:	0137d79b          	srliw	a5,a5,0x13
    800039b0:	015787bb          	addw	a5,a5,s5
    800039b4:	40d7d79b          	sraiw	a5,a5,0xd
    800039b8:	01cb2583          	lw	a1,28(s6)
    800039bc:	9dbd                	addw	a1,a1,a5
    800039be:	855e                	mv	a0,s7
    800039c0:	00000097          	auipc	ra,0x0
    800039c4:	c66080e7          	jalr	-922(ra) # 80003626 <bread>
    800039c8:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800039ca:	004b2503          	lw	a0,4(s6)
    800039ce:	000a849b          	sext.w	s1,s5
    800039d2:	8762                	mv	a4,s8
    800039d4:	faa4fde3          	bgeu	s1,a0,8000398e <balloc+0xa8>
      m = 1 << (bi % 8);
    800039d8:	00777693          	andi	a3,a4,7
    800039dc:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    800039e0:	41f7579b          	sraiw	a5,a4,0x1f
    800039e4:	01d7d79b          	srliw	a5,a5,0x1d
    800039e8:	9fb9                	addw	a5,a5,a4
    800039ea:	4037d79b          	sraiw	a5,a5,0x3
    800039ee:	00f90633          	add	a2,s2,a5
    800039f2:	05864603          	lbu	a2,88(a2)
    800039f6:	00c6f5b3          	and	a1,a3,a2
    800039fa:	d585                	beqz	a1,80003922 <balloc+0x3c>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800039fc:	2705                	addiw	a4,a4,1
    800039fe:	2485                	addiw	s1,s1,1
    80003a00:	fd471ae3          	bne	a4,s4,800039d4 <balloc+0xee>
    80003a04:	b769                	j	8000398e <balloc+0xa8>
    80003a06:	6906                	ld	s2,64(sp)
    80003a08:	79e2                	ld	s3,56(sp)
    80003a0a:	7a42                	ld	s4,48(sp)
    80003a0c:	7aa2                	ld	s5,40(sp)
    80003a0e:	7b02                	ld	s6,32(sp)
    80003a10:	6be2                	ld	s7,24(sp)
    80003a12:	6c42                	ld	s8,16(sp)
    80003a14:	6ca2                	ld	s9,8(sp)
  printf("balloc: out of blocks\n");
    80003a16:	00005517          	auipc	a0,0x5
    80003a1a:	b3250513          	addi	a0,a0,-1230 # 80008548 <etext+0x548>
    80003a1e:	ffffd097          	auipc	ra,0xffffd
    80003a22:	b8c080e7          	jalr	-1140(ra) # 800005aa <printf>
  return 0;
    80003a26:	4481                	li	s1,0
    80003a28:	bfa9                	j	80003982 <balloc+0x9c>

0000000080003a2a <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80003a2a:	7179                	addi	sp,sp,-48
    80003a2c:	f406                	sd	ra,40(sp)
    80003a2e:	f022                	sd	s0,32(sp)
    80003a30:	ec26                	sd	s1,24(sp)
    80003a32:	e84a                	sd	s2,16(sp)
    80003a34:	e44e                	sd	s3,8(sp)
    80003a36:	1800                	addi	s0,sp,48
    80003a38:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    80003a3a:	47ad                	li	a5,11
    80003a3c:	02b7e863          	bltu	a5,a1,80003a6c <bmap+0x42>
    if((addr = ip->addrs[bn]) == 0){
    80003a40:	02059793          	slli	a5,a1,0x20
    80003a44:	01e7d593          	srli	a1,a5,0x1e
    80003a48:	00b504b3          	add	s1,a0,a1
    80003a4c:	0504a903          	lw	s2,80(s1)
    80003a50:	08091263          	bnez	s2,80003ad4 <bmap+0xaa>
      addr = balloc(ip->dev);
    80003a54:	4108                	lw	a0,0(a0)
    80003a56:	00000097          	auipc	ra,0x0
    80003a5a:	e90080e7          	jalr	-368(ra) # 800038e6 <balloc>
    80003a5e:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    80003a62:	06090963          	beqz	s2,80003ad4 <bmap+0xaa>
        return 0;
      ip->addrs[bn] = addr;
    80003a66:	0524a823          	sw	s2,80(s1)
    80003a6a:	a0ad                	j	80003ad4 <bmap+0xaa>
    }
    return addr;
  }
  bn -= NDIRECT;
    80003a6c:	ff45849b          	addiw	s1,a1,-12
    80003a70:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    80003a74:	0ff00793          	li	a5,255
    80003a78:	08e7e863          	bltu	a5,a4,80003b08 <bmap+0xde>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    80003a7c:	08052903          	lw	s2,128(a0)
    80003a80:	00091f63          	bnez	s2,80003a9e <bmap+0x74>
      addr = balloc(ip->dev);
    80003a84:	4108                	lw	a0,0(a0)
    80003a86:	00000097          	auipc	ra,0x0
    80003a8a:	e60080e7          	jalr	-416(ra) # 800038e6 <balloc>
    80003a8e:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    80003a92:	04090163          	beqz	s2,80003ad4 <bmap+0xaa>
    80003a96:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80003a98:	0929a023          	sw	s2,128(s3)
    80003a9c:	a011                	j	80003aa0 <bmap+0x76>
    80003a9e:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    80003aa0:	85ca                	mv	a1,s2
    80003aa2:	0009a503          	lw	a0,0(s3)
    80003aa6:	00000097          	auipc	ra,0x0
    80003aaa:	b80080e7          	jalr	-1152(ra) # 80003626 <bread>
    80003aae:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    80003ab0:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    80003ab4:	02049713          	slli	a4,s1,0x20
    80003ab8:	01e75593          	srli	a1,a4,0x1e
    80003abc:	00b784b3          	add	s1,a5,a1
    80003ac0:	0004a903          	lw	s2,0(s1)
    80003ac4:	02090063          	beqz	s2,80003ae4 <bmap+0xba>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80003ac8:	8552                	mv	a0,s4
    80003aca:	00000097          	auipc	ra,0x0
    80003ace:	c8c080e7          	jalr	-884(ra) # 80003756 <brelse>
    return addr;
    80003ad2:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80003ad4:	854a                	mv	a0,s2
    80003ad6:	70a2                	ld	ra,40(sp)
    80003ad8:	7402                	ld	s0,32(sp)
    80003ada:	64e2                	ld	s1,24(sp)
    80003adc:	6942                	ld	s2,16(sp)
    80003ade:	69a2                	ld	s3,8(sp)
    80003ae0:	6145                	addi	sp,sp,48
    80003ae2:	8082                	ret
      addr = balloc(ip->dev);
    80003ae4:	0009a503          	lw	a0,0(s3)
    80003ae8:	00000097          	auipc	ra,0x0
    80003aec:	dfe080e7          	jalr	-514(ra) # 800038e6 <balloc>
    80003af0:	0005091b          	sext.w	s2,a0
      if(addr){
    80003af4:	fc090ae3          	beqz	s2,80003ac8 <bmap+0x9e>
        a[bn] = addr;
    80003af8:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    80003afc:	8552                	mv	a0,s4
    80003afe:	00001097          	auipc	ra,0x1
    80003b02:	f02080e7          	jalr	-254(ra) # 80004a00 <log_write>
    80003b06:	b7c9                	j	80003ac8 <bmap+0x9e>
    80003b08:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80003b0a:	00005517          	auipc	a0,0x5
    80003b0e:	a5650513          	addi	a0,a0,-1450 # 80008560 <etext+0x560>
    80003b12:	ffffd097          	auipc	ra,0xffffd
    80003b16:	a4e080e7          	jalr	-1458(ra) # 80000560 <panic>

0000000080003b1a <iget>:
{
    80003b1a:	7179                	addi	sp,sp,-48
    80003b1c:	f406                	sd	ra,40(sp)
    80003b1e:	f022                	sd	s0,32(sp)
    80003b20:	ec26                	sd	s1,24(sp)
    80003b22:	e84a                	sd	s2,16(sp)
    80003b24:	e44e                	sd	s3,8(sp)
    80003b26:	e052                	sd	s4,0(sp)
    80003b28:	1800                	addi	s0,sp,48
    80003b2a:	89aa                	mv	s3,a0
    80003b2c:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80003b2e:	00021517          	auipc	a0,0x21
    80003b32:	37a50513          	addi	a0,a0,890 # 80024ea8 <itable>
    80003b36:	ffffd097          	auipc	ra,0xffffd
    80003b3a:	102080e7          	jalr	258(ra) # 80000c38 <acquire>
  empty = 0;
    80003b3e:	4901                	li	s2,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80003b40:	00021497          	auipc	s1,0x21
    80003b44:	38048493          	addi	s1,s1,896 # 80024ec0 <itable+0x18>
    80003b48:	00023697          	auipc	a3,0x23
    80003b4c:	e0868693          	addi	a3,a3,-504 # 80026950 <log>
    80003b50:	a039                	j	80003b5e <iget+0x44>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80003b52:	02090b63          	beqz	s2,80003b88 <iget+0x6e>
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80003b56:	08848493          	addi	s1,s1,136
    80003b5a:	02d48a63          	beq	s1,a3,80003b8e <iget+0x74>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    80003b5e:	449c                	lw	a5,8(s1)
    80003b60:	fef059e3          	blez	a5,80003b52 <iget+0x38>
    80003b64:	4098                	lw	a4,0(s1)
    80003b66:	ff3716e3          	bne	a4,s3,80003b52 <iget+0x38>
    80003b6a:	40d8                	lw	a4,4(s1)
    80003b6c:	ff4713e3          	bne	a4,s4,80003b52 <iget+0x38>
      ip->ref++;
    80003b70:	2785                	addiw	a5,a5,1
    80003b72:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80003b74:	00021517          	auipc	a0,0x21
    80003b78:	33450513          	addi	a0,a0,820 # 80024ea8 <itable>
    80003b7c:	ffffd097          	auipc	ra,0xffffd
    80003b80:	170080e7          	jalr	368(ra) # 80000cec <release>
      return ip;
    80003b84:	8926                	mv	s2,s1
    80003b86:	a03d                	j	80003bb4 <iget+0x9a>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80003b88:	f7f9                	bnez	a5,80003b56 <iget+0x3c>
      empty = ip;
    80003b8a:	8926                	mv	s2,s1
    80003b8c:	b7e9                	j	80003b56 <iget+0x3c>
  if(empty == 0)
    80003b8e:	02090c63          	beqz	s2,80003bc6 <iget+0xac>
  ip->dev = dev;
    80003b92:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    80003b96:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    80003b9a:	4785                	li	a5,1
    80003b9c:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    80003ba0:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    80003ba4:	00021517          	auipc	a0,0x21
    80003ba8:	30450513          	addi	a0,a0,772 # 80024ea8 <itable>
    80003bac:	ffffd097          	auipc	ra,0xffffd
    80003bb0:	140080e7          	jalr	320(ra) # 80000cec <release>
}
    80003bb4:	854a                	mv	a0,s2
    80003bb6:	70a2                	ld	ra,40(sp)
    80003bb8:	7402                	ld	s0,32(sp)
    80003bba:	64e2                	ld	s1,24(sp)
    80003bbc:	6942                	ld	s2,16(sp)
    80003bbe:	69a2                	ld	s3,8(sp)
    80003bc0:	6a02                	ld	s4,0(sp)
    80003bc2:	6145                	addi	sp,sp,48
    80003bc4:	8082                	ret
    panic("iget: no inodes");
    80003bc6:	00005517          	auipc	a0,0x5
    80003bca:	9b250513          	addi	a0,a0,-1614 # 80008578 <etext+0x578>
    80003bce:	ffffd097          	auipc	ra,0xffffd
    80003bd2:	992080e7          	jalr	-1646(ra) # 80000560 <panic>

0000000080003bd6 <fsinit>:
fsinit(int dev) {
    80003bd6:	7179                	addi	sp,sp,-48
    80003bd8:	f406                	sd	ra,40(sp)
    80003bda:	f022                	sd	s0,32(sp)
    80003bdc:	ec26                	sd	s1,24(sp)
    80003bde:	e84a                	sd	s2,16(sp)
    80003be0:	e44e                	sd	s3,8(sp)
    80003be2:	1800                	addi	s0,sp,48
    80003be4:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80003be6:	4585                	li	a1,1
    80003be8:	00000097          	auipc	ra,0x0
    80003bec:	a3e080e7          	jalr	-1474(ra) # 80003626 <bread>
    80003bf0:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80003bf2:	00021997          	auipc	s3,0x21
    80003bf6:	29698993          	addi	s3,s3,662 # 80024e88 <sb>
    80003bfa:	02000613          	li	a2,32
    80003bfe:	05850593          	addi	a1,a0,88
    80003c02:	854e                	mv	a0,s3
    80003c04:	ffffd097          	auipc	ra,0xffffd
    80003c08:	18c080e7          	jalr	396(ra) # 80000d90 <memmove>
  brelse(bp);
    80003c0c:	8526                	mv	a0,s1
    80003c0e:	00000097          	auipc	ra,0x0
    80003c12:	b48080e7          	jalr	-1208(ra) # 80003756 <brelse>
  if(sb.magic != FSMAGIC)
    80003c16:	0009a703          	lw	a4,0(s3)
    80003c1a:	102037b7          	lui	a5,0x10203
    80003c1e:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003c22:	02f71263          	bne	a4,a5,80003c46 <fsinit+0x70>
  initlog(dev, &sb);
    80003c26:	00021597          	auipc	a1,0x21
    80003c2a:	26258593          	addi	a1,a1,610 # 80024e88 <sb>
    80003c2e:	854a                	mv	a0,s2
    80003c30:	00001097          	auipc	ra,0x1
    80003c34:	b60080e7          	jalr	-1184(ra) # 80004790 <initlog>
}
    80003c38:	70a2                	ld	ra,40(sp)
    80003c3a:	7402                	ld	s0,32(sp)
    80003c3c:	64e2                	ld	s1,24(sp)
    80003c3e:	6942                	ld	s2,16(sp)
    80003c40:	69a2                	ld	s3,8(sp)
    80003c42:	6145                	addi	sp,sp,48
    80003c44:	8082                	ret
    panic("invalid file system");
    80003c46:	00005517          	auipc	a0,0x5
    80003c4a:	94250513          	addi	a0,a0,-1726 # 80008588 <etext+0x588>
    80003c4e:	ffffd097          	auipc	ra,0xffffd
    80003c52:	912080e7          	jalr	-1774(ra) # 80000560 <panic>

0000000080003c56 <iinit>:
{
    80003c56:	7179                	addi	sp,sp,-48
    80003c58:	f406                	sd	ra,40(sp)
    80003c5a:	f022                	sd	s0,32(sp)
    80003c5c:	ec26                	sd	s1,24(sp)
    80003c5e:	e84a                	sd	s2,16(sp)
    80003c60:	e44e                	sd	s3,8(sp)
    80003c62:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80003c64:	00005597          	auipc	a1,0x5
    80003c68:	93c58593          	addi	a1,a1,-1732 # 800085a0 <etext+0x5a0>
    80003c6c:	00021517          	auipc	a0,0x21
    80003c70:	23c50513          	addi	a0,a0,572 # 80024ea8 <itable>
    80003c74:	ffffd097          	auipc	ra,0xffffd
    80003c78:	f34080e7          	jalr	-204(ra) # 80000ba8 <initlock>
  for(i = 0; i < NINODE; i++) {
    80003c7c:	00021497          	auipc	s1,0x21
    80003c80:	25448493          	addi	s1,s1,596 # 80024ed0 <itable+0x28>
    80003c84:	00023997          	auipc	s3,0x23
    80003c88:	cdc98993          	addi	s3,s3,-804 # 80026960 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80003c8c:	00005917          	auipc	s2,0x5
    80003c90:	91c90913          	addi	s2,s2,-1764 # 800085a8 <etext+0x5a8>
    80003c94:	85ca                	mv	a1,s2
    80003c96:	8526                	mv	a0,s1
    80003c98:	00001097          	auipc	ra,0x1
    80003c9c:	e4c080e7          	jalr	-436(ra) # 80004ae4 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    80003ca0:	08848493          	addi	s1,s1,136
    80003ca4:	ff3498e3          	bne	s1,s3,80003c94 <iinit+0x3e>
}
    80003ca8:	70a2                	ld	ra,40(sp)
    80003caa:	7402                	ld	s0,32(sp)
    80003cac:	64e2                	ld	s1,24(sp)
    80003cae:	6942                	ld	s2,16(sp)
    80003cb0:	69a2                	ld	s3,8(sp)
    80003cb2:	6145                	addi	sp,sp,48
    80003cb4:	8082                	ret

0000000080003cb6 <ialloc>:
{
    80003cb6:	7139                	addi	sp,sp,-64
    80003cb8:	fc06                	sd	ra,56(sp)
    80003cba:	f822                	sd	s0,48(sp)
    80003cbc:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    80003cbe:	00021717          	auipc	a4,0x21
    80003cc2:	1d672703          	lw	a4,470(a4) # 80024e94 <sb+0xc>
    80003cc6:	4785                	li	a5,1
    80003cc8:	06e7f463          	bgeu	a5,a4,80003d30 <ialloc+0x7a>
    80003ccc:	f426                	sd	s1,40(sp)
    80003cce:	f04a                	sd	s2,32(sp)
    80003cd0:	ec4e                	sd	s3,24(sp)
    80003cd2:	e852                	sd	s4,16(sp)
    80003cd4:	e456                	sd	s5,8(sp)
    80003cd6:	e05a                	sd	s6,0(sp)
    80003cd8:	8aaa                	mv	s5,a0
    80003cda:	8b2e                	mv	s6,a1
    80003cdc:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    80003cde:	00021a17          	auipc	s4,0x21
    80003ce2:	1aaa0a13          	addi	s4,s4,426 # 80024e88 <sb>
    80003ce6:	00495593          	srli	a1,s2,0x4
    80003cea:	018a2783          	lw	a5,24(s4)
    80003cee:	9dbd                	addw	a1,a1,a5
    80003cf0:	8556                	mv	a0,s5
    80003cf2:	00000097          	auipc	ra,0x0
    80003cf6:	934080e7          	jalr	-1740(ra) # 80003626 <bread>
    80003cfa:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    80003cfc:	05850993          	addi	s3,a0,88
    80003d00:	00f97793          	andi	a5,s2,15
    80003d04:	079a                	slli	a5,a5,0x6
    80003d06:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    80003d08:	00099783          	lh	a5,0(s3)
    80003d0c:	cf9d                	beqz	a5,80003d4a <ialloc+0x94>
    brelse(bp);
    80003d0e:	00000097          	auipc	ra,0x0
    80003d12:	a48080e7          	jalr	-1464(ra) # 80003756 <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    80003d16:	0905                	addi	s2,s2,1
    80003d18:	00ca2703          	lw	a4,12(s4)
    80003d1c:	0009079b          	sext.w	a5,s2
    80003d20:	fce7e3e3          	bltu	a5,a4,80003ce6 <ialloc+0x30>
    80003d24:	74a2                	ld	s1,40(sp)
    80003d26:	7902                	ld	s2,32(sp)
    80003d28:	69e2                	ld	s3,24(sp)
    80003d2a:	6a42                	ld	s4,16(sp)
    80003d2c:	6aa2                	ld	s5,8(sp)
    80003d2e:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    80003d30:	00005517          	auipc	a0,0x5
    80003d34:	88050513          	addi	a0,a0,-1920 # 800085b0 <etext+0x5b0>
    80003d38:	ffffd097          	auipc	ra,0xffffd
    80003d3c:	872080e7          	jalr	-1934(ra) # 800005aa <printf>
  return 0;
    80003d40:	4501                	li	a0,0
}
    80003d42:	70e2                	ld	ra,56(sp)
    80003d44:	7442                	ld	s0,48(sp)
    80003d46:	6121                	addi	sp,sp,64
    80003d48:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80003d4a:	04000613          	li	a2,64
    80003d4e:	4581                	li	a1,0
    80003d50:	854e                	mv	a0,s3
    80003d52:	ffffd097          	auipc	ra,0xffffd
    80003d56:	fe2080e7          	jalr	-30(ra) # 80000d34 <memset>
      dip->type = type;
    80003d5a:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    80003d5e:	8526                	mv	a0,s1
    80003d60:	00001097          	auipc	ra,0x1
    80003d64:	ca0080e7          	jalr	-864(ra) # 80004a00 <log_write>
      brelse(bp);
    80003d68:	8526                	mv	a0,s1
    80003d6a:	00000097          	auipc	ra,0x0
    80003d6e:	9ec080e7          	jalr	-1556(ra) # 80003756 <brelse>
      return iget(dev, inum);
    80003d72:	0009059b          	sext.w	a1,s2
    80003d76:	8556                	mv	a0,s5
    80003d78:	00000097          	auipc	ra,0x0
    80003d7c:	da2080e7          	jalr	-606(ra) # 80003b1a <iget>
    80003d80:	74a2                	ld	s1,40(sp)
    80003d82:	7902                	ld	s2,32(sp)
    80003d84:	69e2                	ld	s3,24(sp)
    80003d86:	6a42                	ld	s4,16(sp)
    80003d88:	6aa2                	ld	s5,8(sp)
    80003d8a:	6b02                	ld	s6,0(sp)
    80003d8c:	bf5d                	j	80003d42 <ialloc+0x8c>

0000000080003d8e <iupdate>:
{
    80003d8e:	1101                	addi	sp,sp,-32
    80003d90:	ec06                	sd	ra,24(sp)
    80003d92:	e822                	sd	s0,16(sp)
    80003d94:	e426                	sd	s1,8(sp)
    80003d96:	e04a                	sd	s2,0(sp)
    80003d98:	1000                	addi	s0,sp,32
    80003d9a:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003d9c:	415c                	lw	a5,4(a0)
    80003d9e:	0047d79b          	srliw	a5,a5,0x4
    80003da2:	00021597          	auipc	a1,0x21
    80003da6:	0fe5a583          	lw	a1,254(a1) # 80024ea0 <sb+0x18>
    80003daa:	9dbd                	addw	a1,a1,a5
    80003dac:	4108                	lw	a0,0(a0)
    80003dae:	00000097          	auipc	ra,0x0
    80003db2:	878080e7          	jalr	-1928(ra) # 80003626 <bread>
    80003db6:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003db8:	05850793          	addi	a5,a0,88
    80003dbc:	40d8                	lw	a4,4(s1)
    80003dbe:	8b3d                	andi	a4,a4,15
    80003dc0:	071a                	slli	a4,a4,0x6
    80003dc2:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80003dc4:	04449703          	lh	a4,68(s1)
    80003dc8:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003dcc:	04649703          	lh	a4,70(s1)
    80003dd0:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80003dd4:	04849703          	lh	a4,72(s1)
    80003dd8:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003ddc:	04a49703          	lh	a4,74(s1)
    80003de0:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    80003de4:	44f8                	lw	a4,76(s1)
    80003de6:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80003de8:	03400613          	li	a2,52
    80003dec:	05048593          	addi	a1,s1,80
    80003df0:	00c78513          	addi	a0,a5,12
    80003df4:	ffffd097          	auipc	ra,0xffffd
    80003df8:	f9c080e7          	jalr	-100(ra) # 80000d90 <memmove>
  log_write(bp);
    80003dfc:	854a                	mv	a0,s2
    80003dfe:	00001097          	auipc	ra,0x1
    80003e02:	c02080e7          	jalr	-1022(ra) # 80004a00 <log_write>
  brelse(bp);
    80003e06:	854a                	mv	a0,s2
    80003e08:	00000097          	auipc	ra,0x0
    80003e0c:	94e080e7          	jalr	-1714(ra) # 80003756 <brelse>
}
    80003e10:	60e2                	ld	ra,24(sp)
    80003e12:	6442                	ld	s0,16(sp)
    80003e14:	64a2                	ld	s1,8(sp)
    80003e16:	6902                	ld	s2,0(sp)
    80003e18:	6105                	addi	sp,sp,32
    80003e1a:	8082                	ret

0000000080003e1c <idup>:
{
    80003e1c:	1101                	addi	sp,sp,-32
    80003e1e:	ec06                	sd	ra,24(sp)
    80003e20:	e822                	sd	s0,16(sp)
    80003e22:	e426                	sd	s1,8(sp)
    80003e24:	1000                	addi	s0,sp,32
    80003e26:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003e28:	00021517          	auipc	a0,0x21
    80003e2c:	08050513          	addi	a0,a0,128 # 80024ea8 <itable>
    80003e30:	ffffd097          	auipc	ra,0xffffd
    80003e34:	e08080e7          	jalr	-504(ra) # 80000c38 <acquire>
  ip->ref++;
    80003e38:	449c                	lw	a5,8(s1)
    80003e3a:	2785                	addiw	a5,a5,1
    80003e3c:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003e3e:	00021517          	auipc	a0,0x21
    80003e42:	06a50513          	addi	a0,a0,106 # 80024ea8 <itable>
    80003e46:	ffffd097          	auipc	ra,0xffffd
    80003e4a:	ea6080e7          	jalr	-346(ra) # 80000cec <release>
}
    80003e4e:	8526                	mv	a0,s1
    80003e50:	60e2                	ld	ra,24(sp)
    80003e52:	6442                	ld	s0,16(sp)
    80003e54:	64a2                	ld	s1,8(sp)
    80003e56:	6105                	addi	sp,sp,32
    80003e58:	8082                	ret

0000000080003e5a <ilock>:
{
    80003e5a:	1101                	addi	sp,sp,-32
    80003e5c:	ec06                	sd	ra,24(sp)
    80003e5e:	e822                	sd	s0,16(sp)
    80003e60:	e426                	sd	s1,8(sp)
    80003e62:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    80003e64:	c10d                	beqz	a0,80003e86 <ilock+0x2c>
    80003e66:	84aa                	mv	s1,a0
    80003e68:	451c                	lw	a5,8(a0)
    80003e6a:	00f05e63          	blez	a5,80003e86 <ilock+0x2c>
  acquiresleep(&ip->lock);
    80003e6e:	0541                	addi	a0,a0,16
    80003e70:	00001097          	auipc	ra,0x1
    80003e74:	cae080e7          	jalr	-850(ra) # 80004b1e <acquiresleep>
  if(ip->valid == 0){
    80003e78:	40bc                	lw	a5,64(s1)
    80003e7a:	cf99                	beqz	a5,80003e98 <ilock+0x3e>
}
    80003e7c:	60e2                	ld	ra,24(sp)
    80003e7e:	6442                	ld	s0,16(sp)
    80003e80:	64a2                	ld	s1,8(sp)
    80003e82:	6105                	addi	sp,sp,32
    80003e84:	8082                	ret
    80003e86:	e04a                	sd	s2,0(sp)
    panic("ilock");
    80003e88:	00004517          	auipc	a0,0x4
    80003e8c:	74050513          	addi	a0,a0,1856 # 800085c8 <etext+0x5c8>
    80003e90:	ffffc097          	auipc	ra,0xffffc
    80003e94:	6d0080e7          	jalr	1744(ra) # 80000560 <panic>
    80003e98:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003e9a:	40dc                	lw	a5,4(s1)
    80003e9c:	0047d79b          	srliw	a5,a5,0x4
    80003ea0:	00021597          	auipc	a1,0x21
    80003ea4:	0005a583          	lw	a1,0(a1) # 80024ea0 <sb+0x18>
    80003ea8:	9dbd                	addw	a1,a1,a5
    80003eaa:	4088                	lw	a0,0(s1)
    80003eac:	fffff097          	auipc	ra,0xfffff
    80003eb0:	77a080e7          	jalr	1914(ra) # 80003626 <bread>
    80003eb4:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003eb6:	05850593          	addi	a1,a0,88
    80003eba:	40dc                	lw	a5,4(s1)
    80003ebc:	8bbd                	andi	a5,a5,15
    80003ebe:	079a                	slli	a5,a5,0x6
    80003ec0:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80003ec2:	00059783          	lh	a5,0(a1)
    80003ec6:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80003eca:	00259783          	lh	a5,2(a1)
    80003ece:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80003ed2:	00459783          	lh	a5,4(a1)
    80003ed6:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003eda:	00659783          	lh	a5,6(a1)
    80003ede:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    80003ee2:	459c                	lw	a5,8(a1)
    80003ee4:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003ee6:	03400613          	li	a2,52
    80003eea:	05b1                	addi	a1,a1,12
    80003eec:	05048513          	addi	a0,s1,80
    80003ef0:	ffffd097          	auipc	ra,0xffffd
    80003ef4:	ea0080e7          	jalr	-352(ra) # 80000d90 <memmove>
    brelse(bp);
    80003ef8:	854a                	mv	a0,s2
    80003efa:	00000097          	auipc	ra,0x0
    80003efe:	85c080e7          	jalr	-1956(ra) # 80003756 <brelse>
    ip->valid = 1;
    80003f02:	4785                	li	a5,1
    80003f04:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    80003f06:	04449783          	lh	a5,68(s1)
    80003f0a:	c399                	beqz	a5,80003f10 <ilock+0xb6>
    80003f0c:	6902                	ld	s2,0(sp)
    80003f0e:	b7bd                	j	80003e7c <ilock+0x22>
      panic("ilock: no type");
    80003f10:	00004517          	auipc	a0,0x4
    80003f14:	6c050513          	addi	a0,a0,1728 # 800085d0 <etext+0x5d0>
    80003f18:	ffffc097          	auipc	ra,0xffffc
    80003f1c:	648080e7          	jalr	1608(ra) # 80000560 <panic>

0000000080003f20 <iunlock>:
{
    80003f20:	1101                	addi	sp,sp,-32
    80003f22:	ec06                	sd	ra,24(sp)
    80003f24:	e822                	sd	s0,16(sp)
    80003f26:	e426                	sd	s1,8(sp)
    80003f28:	e04a                	sd	s2,0(sp)
    80003f2a:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80003f2c:	c905                	beqz	a0,80003f5c <iunlock+0x3c>
    80003f2e:	84aa                	mv	s1,a0
    80003f30:	01050913          	addi	s2,a0,16
    80003f34:	854a                	mv	a0,s2
    80003f36:	00001097          	auipc	ra,0x1
    80003f3a:	c82080e7          	jalr	-894(ra) # 80004bb8 <holdingsleep>
    80003f3e:	cd19                	beqz	a0,80003f5c <iunlock+0x3c>
    80003f40:	449c                	lw	a5,8(s1)
    80003f42:	00f05d63          	blez	a5,80003f5c <iunlock+0x3c>
  releasesleep(&ip->lock);
    80003f46:	854a                	mv	a0,s2
    80003f48:	00001097          	auipc	ra,0x1
    80003f4c:	c2c080e7          	jalr	-980(ra) # 80004b74 <releasesleep>
}
    80003f50:	60e2                	ld	ra,24(sp)
    80003f52:	6442                	ld	s0,16(sp)
    80003f54:	64a2                	ld	s1,8(sp)
    80003f56:	6902                	ld	s2,0(sp)
    80003f58:	6105                	addi	sp,sp,32
    80003f5a:	8082                	ret
    panic("iunlock");
    80003f5c:	00004517          	auipc	a0,0x4
    80003f60:	68450513          	addi	a0,a0,1668 # 800085e0 <etext+0x5e0>
    80003f64:	ffffc097          	auipc	ra,0xffffc
    80003f68:	5fc080e7          	jalr	1532(ra) # 80000560 <panic>

0000000080003f6c <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003f6c:	7179                	addi	sp,sp,-48
    80003f6e:	f406                	sd	ra,40(sp)
    80003f70:	f022                	sd	s0,32(sp)
    80003f72:	ec26                	sd	s1,24(sp)
    80003f74:	e84a                	sd	s2,16(sp)
    80003f76:	e44e                	sd	s3,8(sp)
    80003f78:	1800                	addi	s0,sp,48
    80003f7a:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    80003f7c:	05050493          	addi	s1,a0,80
    80003f80:	08050913          	addi	s2,a0,128
    80003f84:	a021                	j	80003f8c <itrunc+0x20>
    80003f86:	0491                	addi	s1,s1,4
    80003f88:	01248d63          	beq	s1,s2,80003fa2 <itrunc+0x36>
    if(ip->addrs[i]){
    80003f8c:	408c                	lw	a1,0(s1)
    80003f8e:	dde5                	beqz	a1,80003f86 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    80003f90:	0009a503          	lw	a0,0(s3)
    80003f94:	00000097          	auipc	ra,0x0
    80003f98:	8d6080e7          	jalr	-1834(ra) # 8000386a <bfree>
      ip->addrs[i] = 0;
    80003f9c:	0004a023          	sw	zero,0(s1)
    80003fa0:	b7dd                	j	80003f86 <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    80003fa2:	0809a583          	lw	a1,128(s3)
    80003fa6:	ed99                	bnez	a1,80003fc4 <itrunc+0x58>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003fa8:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003fac:	854e                	mv	a0,s3
    80003fae:	00000097          	auipc	ra,0x0
    80003fb2:	de0080e7          	jalr	-544(ra) # 80003d8e <iupdate>
}
    80003fb6:	70a2                	ld	ra,40(sp)
    80003fb8:	7402                	ld	s0,32(sp)
    80003fba:	64e2                	ld	s1,24(sp)
    80003fbc:	6942                	ld	s2,16(sp)
    80003fbe:	69a2                	ld	s3,8(sp)
    80003fc0:	6145                	addi	sp,sp,48
    80003fc2:	8082                	ret
    80003fc4:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003fc6:	0009a503          	lw	a0,0(s3)
    80003fca:	fffff097          	auipc	ra,0xfffff
    80003fce:	65c080e7          	jalr	1628(ra) # 80003626 <bread>
    80003fd2:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    80003fd4:	05850493          	addi	s1,a0,88
    80003fd8:	45850913          	addi	s2,a0,1112
    80003fdc:	a021                	j	80003fe4 <itrunc+0x78>
    80003fde:	0491                	addi	s1,s1,4
    80003fe0:	01248b63          	beq	s1,s2,80003ff6 <itrunc+0x8a>
      if(a[j])
    80003fe4:	408c                	lw	a1,0(s1)
    80003fe6:	dde5                	beqz	a1,80003fde <itrunc+0x72>
        bfree(ip->dev, a[j]);
    80003fe8:	0009a503          	lw	a0,0(s3)
    80003fec:	00000097          	auipc	ra,0x0
    80003ff0:	87e080e7          	jalr	-1922(ra) # 8000386a <bfree>
    80003ff4:	b7ed                	j	80003fde <itrunc+0x72>
    brelse(bp);
    80003ff6:	8552                	mv	a0,s4
    80003ff8:	fffff097          	auipc	ra,0xfffff
    80003ffc:	75e080e7          	jalr	1886(ra) # 80003756 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80004000:	0809a583          	lw	a1,128(s3)
    80004004:	0009a503          	lw	a0,0(s3)
    80004008:	00000097          	auipc	ra,0x0
    8000400c:	862080e7          	jalr	-1950(ra) # 8000386a <bfree>
    ip->addrs[NDIRECT] = 0;
    80004010:	0809a023          	sw	zero,128(s3)
    80004014:	6a02                	ld	s4,0(sp)
    80004016:	bf49                	j	80003fa8 <itrunc+0x3c>

0000000080004018 <iput>:
{
    80004018:	1101                	addi	sp,sp,-32
    8000401a:	ec06                	sd	ra,24(sp)
    8000401c:	e822                	sd	s0,16(sp)
    8000401e:	e426                	sd	s1,8(sp)
    80004020:	1000                	addi	s0,sp,32
    80004022:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80004024:	00021517          	auipc	a0,0x21
    80004028:	e8450513          	addi	a0,a0,-380 # 80024ea8 <itable>
    8000402c:	ffffd097          	auipc	ra,0xffffd
    80004030:	c0c080e7          	jalr	-1012(ra) # 80000c38 <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80004034:	4498                	lw	a4,8(s1)
    80004036:	4785                	li	a5,1
    80004038:	02f70263          	beq	a4,a5,8000405c <iput+0x44>
  ip->ref--;
    8000403c:	449c                	lw	a5,8(s1)
    8000403e:	37fd                	addiw	a5,a5,-1
    80004040:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80004042:	00021517          	auipc	a0,0x21
    80004046:	e6650513          	addi	a0,a0,-410 # 80024ea8 <itable>
    8000404a:	ffffd097          	auipc	ra,0xffffd
    8000404e:	ca2080e7          	jalr	-862(ra) # 80000cec <release>
}
    80004052:	60e2                	ld	ra,24(sp)
    80004054:	6442                	ld	s0,16(sp)
    80004056:	64a2                	ld	s1,8(sp)
    80004058:	6105                	addi	sp,sp,32
    8000405a:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    8000405c:	40bc                	lw	a5,64(s1)
    8000405e:	dff9                	beqz	a5,8000403c <iput+0x24>
    80004060:	04a49783          	lh	a5,74(s1)
    80004064:	ffe1                	bnez	a5,8000403c <iput+0x24>
    80004066:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    80004068:	01048913          	addi	s2,s1,16
    8000406c:	854a                	mv	a0,s2
    8000406e:	00001097          	auipc	ra,0x1
    80004072:	ab0080e7          	jalr	-1360(ra) # 80004b1e <acquiresleep>
    release(&itable.lock);
    80004076:	00021517          	auipc	a0,0x21
    8000407a:	e3250513          	addi	a0,a0,-462 # 80024ea8 <itable>
    8000407e:	ffffd097          	auipc	ra,0xffffd
    80004082:	c6e080e7          	jalr	-914(ra) # 80000cec <release>
    itrunc(ip);
    80004086:	8526                	mv	a0,s1
    80004088:	00000097          	auipc	ra,0x0
    8000408c:	ee4080e7          	jalr	-284(ra) # 80003f6c <itrunc>
    ip->type = 0;
    80004090:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    80004094:	8526                	mv	a0,s1
    80004096:	00000097          	auipc	ra,0x0
    8000409a:	cf8080e7          	jalr	-776(ra) # 80003d8e <iupdate>
    ip->valid = 0;
    8000409e:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    800040a2:	854a                	mv	a0,s2
    800040a4:	00001097          	auipc	ra,0x1
    800040a8:	ad0080e7          	jalr	-1328(ra) # 80004b74 <releasesleep>
    acquire(&itable.lock);
    800040ac:	00021517          	auipc	a0,0x21
    800040b0:	dfc50513          	addi	a0,a0,-516 # 80024ea8 <itable>
    800040b4:	ffffd097          	auipc	ra,0xffffd
    800040b8:	b84080e7          	jalr	-1148(ra) # 80000c38 <acquire>
    800040bc:	6902                	ld	s2,0(sp)
    800040be:	bfbd                	j	8000403c <iput+0x24>

00000000800040c0 <iunlockput>:
{
    800040c0:	1101                	addi	sp,sp,-32
    800040c2:	ec06                	sd	ra,24(sp)
    800040c4:	e822                	sd	s0,16(sp)
    800040c6:	e426                	sd	s1,8(sp)
    800040c8:	1000                	addi	s0,sp,32
    800040ca:	84aa                	mv	s1,a0
  iunlock(ip);
    800040cc:	00000097          	auipc	ra,0x0
    800040d0:	e54080e7          	jalr	-428(ra) # 80003f20 <iunlock>
  iput(ip);
    800040d4:	8526                	mv	a0,s1
    800040d6:	00000097          	auipc	ra,0x0
    800040da:	f42080e7          	jalr	-190(ra) # 80004018 <iput>
}
    800040de:	60e2                	ld	ra,24(sp)
    800040e0:	6442                	ld	s0,16(sp)
    800040e2:	64a2                	ld	s1,8(sp)
    800040e4:	6105                	addi	sp,sp,32
    800040e6:	8082                	ret

00000000800040e8 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    800040e8:	1141                	addi	sp,sp,-16
    800040ea:	e422                	sd	s0,8(sp)
    800040ec:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    800040ee:	411c                	lw	a5,0(a0)
    800040f0:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    800040f2:	415c                	lw	a5,4(a0)
    800040f4:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    800040f6:	04451783          	lh	a5,68(a0)
    800040fa:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    800040fe:	04a51783          	lh	a5,74(a0)
    80004102:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80004106:	04c56783          	lwu	a5,76(a0)
    8000410a:	e99c                	sd	a5,16(a1)
}
    8000410c:	6422                	ld	s0,8(sp)
    8000410e:	0141                	addi	sp,sp,16
    80004110:	8082                	ret

0000000080004112 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80004112:	457c                	lw	a5,76(a0)
    80004114:	10d7e563          	bltu	a5,a3,8000421e <readi+0x10c>
{
    80004118:	7159                	addi	sp,sp,-112
    8000411a:	f486                	sd	ra,104(sp)
    8000411c:	f0a2                	sd	s0,96(sp)
    8000411e:	eca6                	sd	s1,88(sp)
    80004120:	e0d2                	sd	s4,64(sp)
    80004122:	fc56                	sd	s5,56(sp)
    80004124:	f85a                	sd	s6,48(sp)
    80004126:	f45e                	sd	s7,40(sp)
    80004128:	1880                	addi	s0,sp,112
    8000412a:	8b2a                	mv	s6,a0
    8000412c:	8bae                	mv	s7,a1
    8000412e:	8a32                	mv	s4,a2
    80004130:	84b6                	mv	s1,a3
    80004132:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    80004134:	9f35                	addw	a4,a4,a3
    return 0;
    80004136:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80004138:	0cd76a63          	bltu	a4,a3,8000420c <readi+0xfa>
    8000413c:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    8000413e:	00e7f463          	bgeu	a5,a4,80004146 <readi+0x34>
    n = ip->size - off;
    80004142:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80004146:	0a0a8963          	beqz	s5,800041f8 <readi+0xe6>
    8000414a:	e8ca                	sd	s2,80(sp)
    8000414c:	f062                	sd	s8,32(sp)
    8000414e:	ec66                	sd	s9,24(sp)
    80004150:	e86a                	sd	s10,16(sp)
    80004152:	e46e                	sd	s11,8(sp)
    80004154:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80004156:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    8000415a:	5c7d                	li	s8,-1
    8000415c:	a82d                	j	80004196 <readi+0x84>
    8000415e:	020d1d93          	slli	s11,s10,0x20
    80004162:	020ddd93          	srli	s11,s11,0x20
    80004166:	05890613          	addi	a2,s2,88
    8000416a:	86ee                	mv	a3,s11
    8000416c:	963a                	add	a2,a2,a4
    8000416e:	85d2                	mv	a1,s4
    80004170:	855e                	mv	a0,s7
    80004172:	ffffe097          	auipc	ra,0xffffe
    80004176:	5d0080e7          	jalr	1488(ra) # 80002742 <either_copyout>
    8000417a:	05850d63          	beq	a0,s8,800041d4 <readi+0xc2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    8000417e:	854a                	mv	a0,s2
    80004180:	fffff097          	auipc	ra,0xfffff
    80004184:	5d6080e7          	jalr	1494(ra) # 80003756 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80004188:	013d09bb          	addw	s3,s10,s3
    8000418c:	009d04bb          	addw	s1,s10,s1
    80004190:	9a6e                	add	s4,s4,s11
    80004192:	0559fd63          	bgeu	s3,s5,800041ec <readi+0xda>
    uint addr = bmap(ip, off/BSIZE);
    80004196:	00a4d59b          	srliw	a1,s1,0xa
    8000419a:	855a                	mv	a0,s6
    8000419c:	00000097          	auipc	ra,0x0
    800041a0:	88e080e7          	jalr	-1906(ra) # 80003a2a <bmap>
    800041a4:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    800041a8:	c9b1                	beqz	a1,800041fc <readi+0xea>
    bp = bread(ip->dev, addr);
    800041aa:	000b2503          	lw	a0,0(s6)
    800041ae:	fffff097          	auipc	ra,0xfffff
    800041b2:	478080e7          	jalr	1144(ra) # 80003626 <bread>
    800041b6:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    800041b8:	3ff4f713          	andi	a4,s1,1023
    800041bc:	40ec87bb          	subw	a5,s9,a4
    800041c0:	413a86bb          	subw	a3,s5,s3
    800041c4:	8d3e                	mv	s10,a5
    800041c6:	2781                	sext.w	a5,a5
    800041c8:	0006861b          	sext.w	a2,a3
    800041cc:	f8f679e3          	bgeu	a2,a5,8000415e <readi+0x4c>
    800041d0:	8d36                	mv	s10,a3
    800041d2:	b771                	j	8000415e <readi+0x4c>
      brelse(bp);
    800041d4:	854a                	mv	a0,s2
    800041d6:	fffff097          	auipc	ra,0xfffff
    800041da:	580080e7          	jalr	1408(ra) # 80003756 <brelse>
      tot = -1;
    800041de:	59fd                	li	s3,-1
      break;
    800041e0:	6946                	ld	s2,80(sp)
    800041e2:	7c02                	ld	s8,32(sp)
    800041e4:	6ce2                	ld	s9,24(sp)
    800041e6:	6d42                	ld	s10,16(sp)
    800041e8:	6da2                	ld	s11,8(sp)
    800041ea:	a831                	j	80004206 <readi+0xf4>
    800041ec:	6946                	ld	s2,80(sp)
    800041ee:	7c02                	ld	s8,32(sp)
    800041f0:	6ce2                	ld	s9,24(sp)
    800041f2:	6d42                	ld	s10,16(sp)
    800041f4:	6da2                	ld	s11,8(sp)
    800041f6:	a801                	j	80004206 <readi+0xf4>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800041f8:	89d6                	mv	s3,s5
    800041fa:	a031                	j	80004206 <readi+0xf4>
    800041fc:	6946                	ld	s2,80(sp)
    800041fe:	7c02                	ld	s8,32(sp)
    80004200:	6ce2                	ld	s9,24(sp)
    80004202:	6d42                	ld	s10,16(sp)
    80004204:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80004206:	0009851b          	sext.w	a0,s3
    8000420a:	69a6                	ld	s3,72(sp)
}
    8000420c:	70a6                	ld	ra,104(sp)
    8000420e:	7406                	ld	s0,96(sp)
    80004210:	64e6                	ld	s1,88(sp)
    80004212:	6a06                	ld	s4,64(sp)
    80004214:	7ae2                	ld	s5,56(sp)
    80004216:	7b42                	ld	s6,48(sp)
    80004218:	7ba2                	ld	s7,40(sp)
    8000421a:	6165                	addi	sp,sp,112
    8000421c:	8082                	ret
    return 0;
    8000421e:	4501                	li	a0,0
}
    80004220:	8082                	ret

0000000080004222 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80004222:	457c                	lw	a5,76(a0)
    80004224:	10d7ee63          	bltu	a5,a3,80004340 <writei+0x11e>
{
    80004228:	7159                	addi	sp,sp,-112
    8000422a:	f486                	sd	ra,104(sp)
    8000422c:	f0a2                	sd	s0,96(sp)
    8000422e:	e8ca                	sd	s2,80(sp)
    80004230:	e0d2                	sd	s4,64(sp)
    80004232:	fc56                	sd	s5,56(sp)
    80004234:	f85a                	sd	s6,48(sp)
    80004236:	f45e                	sd	s7,40(sp)
    80004238:	1880                	addi	s0,sp,112
    8000423a:	8aaa                	mv	s5,a0
    8000423c:	8bae                	mv	s7,a1
    8000423e:	8a32                	mv	s4,a2
    80004240:	8936                	mv	s2,a3
    80004242:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80004244:	00e687bb          	addw	a5,a3,a4
    80004248:	0ed7ee63          	bltu	a5,a3,80004344 <writei+0x122>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    8000424c:	00043737          	lui	a4,0x43
    80004250:	0ef76c63          	bltu	a4,a5,80004348 <writei+0x126>
    80004254:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80004256:	0c0b0d63          	beqz	s6,80004330 <writei+0x10e>
    8000425a:	eca6                	sd	s1,88(sp)
    8000425c:	f062                	sd	s8,32(sp)
    8000425e:	ec66                	sd	s9,24(sp)
    80004260:	e86a                	sd	s10,16(sp)
    80004262:	e46e                	sd	s11,8(sp)
    80004264:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80004266:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    8000426a:	5c7d                	li	s8,-1
    8000426c:	a091                	j	800042b0 <writei+0x8e>
    8000426e:	020d1d93          	slli	s11,s10,0x20
    80004272:	020ddd93          	srli	s11,s11,0x20
    80004276:	05848513          	addi	a0,s1,88
    8000427a:	86ee                	mv	a3,s11
    8000427c:	8652                	mv	a2,s4
    8000427e:	85de                	mv	a1,s7
    80004280:	953a                	add	a0,a0,a4
    80004282:	ffffe097          	auipc	ra,0xffffe
    80004286:	516080e7          	jalr	1302(ra) # 80002798 <either_copyin>
    8000428a:	07850263          	beq	a0,s8,800042ee <writei+0xcc>
      brelse(bp);
      break;
    }
    log_write(bp);
    8000428e:	8526                	mv	a0,s1
    80004290:	00000097          	auipc	ra,0x0
    80004294:	770080e7          	jalr	1904(ra) # 80004a00 <log_write>
    brelse(bp);
    80004298:	8526                	mv	a0,s1
    8000429a:	fffff097          	auipc	ra,0xfffff
    8000429e:	4bc080e7          	jalr	1212(ra) # 80003756 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800042a2:	013d09bb          	addw	s3,s10,s3
    800042a6:	012d093b          	addw	s2,s10,s2
    800042aa:	9a6e                	add	s4,s4,s11
    800042ac:	0569f663          	bgeu	s3,s6,800042f8 <writei+0xd6>
    uint addr = bmap(ip, off/BSIZE);
    800042b0:	00a9559b          	srliw	a1,s2,0xa
    800042b4:	8556                	mv	a0,s5
    800042b6:	fffff097          	auipc	ra,0xfffff
    800042ba:	774080e7          	jalr	1908(ra) # 80003a2a <bmap>
    800042be:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    800042c2:	c99d                	beqz	a1,800042f8 <writei+0xd6>
    bp = bread(ip->dev, addr);
    800042c4:	000aa503          	lw	a0,0(s5)
    800042c8:	fffff097          	auipc	ra,0xfffff
    800042cc:	35e080e7          	jalr	862(ra) # 80003626 <bread>
    800042d0:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    800042d2:	3ff97713          	andi	a4,s2,1023
    800042d6:	40ec87bb          	subw	a5,s9,a4
    800042da:	413b06bb          	subw	a3,s6,s3
    800042de:	8d3e                	mv	s10,a5
    800042e0:	2781                	sext.w	a5,a5
    800042e2:	0006861b          	sext.w	a2,a3
    800042e6:	f8f674e3          	bgeu	a2,a5,8000426e <writei+0x4c>
    800042ea:	8d36                	mv	s10,a3
    800042ec:	b749                	j	8000426e <writei+0x4c>
      brelse(bp);
    800042ee:	8526                	mv	a0,s1
    800042f0:	fffff097          	auipc	ra,0xfffff
    800042f4:	466080e7          	jalr	1126(ra) # 80003756 <brelse>
  }

  if(off > ip->size)
    800042f8:	04caa783          	lw	a5,76(s5)
    800042fc:	0327fc63          	bgeu	a5,s2,80004334 <writei+0x112>
    ip->size = off;
    80004300:	052aa623          	sw	s2,76(s5)
    80004304:	64e6                	ld	s1,88(sp)
    80004306:	7c02                	ld	s8,32(sp)
    80004308:	6ce2                	ld	s9,24(sp)
    8000430a:	6d42                	ld	s10,16(sp)
    8000430c:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    8000430e:	8556                	mv	a0,s5
    80004310:	00000097          	auipc	ra,0x0
    80004314:	a7e080e7          	jalr	-1410(ra) # 80003d8e <iupdate>

  return tot;
    80004318:	0009851b          	sext.w	a0,s3
    8000431c:	69a6                	ld	s3,72(sp)
}
    8000431e:	70a6                	ld	ra,104(sp)
    80004320:	7406                	ld	s0,96(sp)
    80004322:	6946                	ld	s2,80(sp)
    80004324:	6a06                	ld	s4,64(sp)
    80004326:	7ae2                	ld	s5,56(sp)
    80004328:	7b42                	ld	s6,48(sp)
    8000432a:	7ba2                	ld	s7,40(sp)
    8000432c:	6165                	addi	sp,sp,112
    8000432e:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80004330:	89da                	mv	s3,s6
    80004332:	bff1                	j	8000430e <writei+0xec>
    80004334:	64e6                	ld	s1,88(sp)
    80004336:	7c02                	ld	s8,32(sp)
    80004338:	6ce2                	ld	s9,24(sp)
    8000433a:	6d42                	ld	s10,16(sp)
    8000433c:	6da2                	ld	s11,8(sp)
    8000433e:	bfc1                	j	8000430e <writei+0xec>
    return -1;
    80004340:	557d                	li	a0,-1
}
    80004342:	8082                	ret
    return -1;
    80004344:	557d                	li	a0,-1
    80004346:	bfe1                	j	8000431e <writei+0xfc>
    return -1;
    80004348:	557d                	li	a0,-1
    8000434a:	bfd1                	j	8000431e <writei+0xfc>

000000008000434c <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    8000434c:	1141                	addi	sp,sp,-16
    8000434e:	e406                	sd	ra,8(sp)
    80004350:	e022                	sd	s0,0(sp)
    80004352:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80004354:	4639                	li	a2,14
    80004356:	ffffd097          	auipc	ra,0xffffd
    8000435a:	aae080e7          	jalr	-1362(ra) # 80000e04 <strncmp>
}
    8000435e:	60a2                	ld	ra,8(sp)
    80004360:	6402                	ld	s0,0(sp)
    80004362:	0141                	addi	sp,sp,16
    80004364:	8082                	ret

0000000080004366 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80004366:	7139                	addi	sp,sp,-64
    80004368:	fc06                	sd	ra,56(sp)
    8000436a:	f822                	sd	s0,48(sp)
    8000436c:	f426                	sd	s1,40(sp)
    8000436e:	f04a                	sd	s2,32(sp)
    80004370:	ec4e                	sd	s3,24(sp)
    80004372:	e852                	sd	s4,16(sp)
    80004374:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    80004376:	04451703          	lh	a4,68(a0)
    8000437a:	4785                	li	a5,1
    8000437c:	00f71a63          	bne	a4,a5,80004390 <dirlookup+0x2a>
    80004380:	892a                	mv	s2,a0
    80004382:	89ae                	mv	s3,a1
    80004384:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    80004386:	457c                	lw	a5,76(a0)
    80004388:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    8000438a:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    8000438c:	e79d                	bnez	a5,800043ba <dirlookup+0x54>
    8000438e:	a8a5                	j	80004406 <dirlookup+0xa0>
    panic("dirlookup not DIR");
    80004390:	00004517          	auipc	a0,0x4
    80004394:	25850513          	addi	a0,a0,600 # 800085e8 <etext+0x5e8>
    80004398:	ffffc097          	auipc	ra,0xffffc
    8000439c:	1c8080e7          	jalr	456(ra) # 80000560 <panic>
      panic("dirlookup read");
    800043a0:	00004517          	auipc	a0,0x4
    800043a4:	26050513          	addi	a0,a0,608 # 80008600 <etext+0x600>
    800043a8:	ffffc097          	auipc	ra,0xffffc
    800043ac:	1b8080e7          	jalr	440(ra) # 80000560 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    800043b0:	24c1                	addiw	s1,s1,16
    800043b2:	04c92783          	lw	a5,76(s2)
    800043b6:	04f4f763          	bgeu	s1,a5,80004404 <dirlookup+0x9e>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800043ba:	4741                	li	a4,16
    800043bc:	86a6                	mv	a3,s1
    800043be:	fc040613          	addi	a2,s0,-64
    800043c2:	4581                	li	a1,0
    800043c4:	854a                	mv	a0,s2
    800043c6:	00000097          	auipc	ra,0x0
    800043ca:	d4c080e7          	jalr	-692(ra) # 80004112 <readi>
    800043ce:	47c1                	li	a5,16
    800043d0:	fcf518e3          	bne	a0,a5,800043a0 <dirlookup+0x3a>
    if(de.inum == 0)
    800043d4:	fc045783          	lhu	a5,-64(s0)
    800043d8:	dfe1                	beqz	a5,800043b0 <dirlookup+0x4a>
    if(namecmp(name, de.name) == 0){
    800043da:	fc240593          	addi	a1,s0,-62
    800043de:	854e                	mv	a0,s3
    800043e0:	00000097          	auipc	ra,0x0
    800043e4:	f6c080e7          	jalr	-148(ra) # 8000434c <namecmp>
    800043e8:	f561                	bnez	a0,800043b0 <dirlookup+0x4a>
      if(poff)
    800043ea:	000a0463          	beqz	s4,800043f2 <dirlookup+0x8c>
        *poff = off;
    800043ee:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    800043f2:	fc045583          	lhu	a1,-64(s0)
    800043f6:	00092503          	lw	a0,0(s2)
    800043fa:	fffff097          	auipc	ra,0xfffff
    800043fe:	720080e7          	jalr	1824(ra) # 80003b1a <iget>
    80004402:	a011                	j	80004406 <dirlookup+0xa0>
  return 0;
    80004404:	4501                	li	a0,0
}
    80004406:	70e2                	ld	ra,56(sp)
    80004408:	7442                	ld	s0,48(sp)
    8000440a:	74a2                	ld	s1,40(sp)
    8000440c:	7902                	ld	s2,32(sp)
    8000440e:	69e2                	ld	s3,24(sp)
    80004410:	6a42                	ld	s4,16(sp)
    80004412:	6121                	addi	sp,sp,64
    80004414:	8082                	ret

0000000080004416 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80004416:	711d                	addi	sp,sp,-96
    80004418:	ec86                	sd	ra,88(sp)
    8000441a:	e8a2                	sd	s0,80(sp)
    8000441c:	e4a6                	sd	s1,72(sp)
    8000441e:	e0ca                	sd	s2,64(sp)
    80004420:	fc4e                	sd	s3,56(sp)
    80004422:	f852                	sd	s4,48(sp)
    80004424:	f456                	sd	s5,40(sp)
    80004426:	f05a                	sd	s6,32(sp)
    80004428:	ec5e                	sd	s7,24(sp)
    8000442a:	e862                	sd	s8,16(sp)
    8000442c:	e466                	sd	s9,8(sp)
    8000442e:	1080                	addi	s0,sp,96
    80004430:	84aa                	mv	s1,a0
    80004432:	8b2e                	mv	s6,a1
    80004434:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80004436:	00054703          	lbu	a4,0(a0)
    8000443a:	02f00793          	li	a5,47
    8000443e:	02f70263          	beq	a4,a5,80004462 <namex+0x4c>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80004442:	ffffd097          	auipc	ra,0xffffd
    80004446:	634080e7          	jalr	1588(ra) # 80001a76 <myproc>
    8000444a:	15053503          	ld	a0,336(a0)
    8000444e:	00000097          	auipc	ra,0x0
    80004452:	9ce080e7          	jalr	-1586(ra) # 80003e1c <idup>
    80004456:	8a2a                	mv	s4,a0
  while(*path == '/')
    80004458:	02f00913          	li	s2,47
  if(len >= DIRSIZ)
    8000445c:	4c35                	li	s8,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    8000445e:	4b85                	li	s7,1
    80004460:	a875                	j	8000451c <namex+0x106>
    ip = iget(ROOTDEV, ROOTINO);
    80004462:	4585                	li	a1,1
    80004464:	4505                	li	a0,1
    80004466:	fffff097          	auipc	ra,0xfffff
    8000446a:	6b4080e7          	jalr	1716(ra) # 80003b1a <iget>
    8000446e:	8a2a                	mv	s4,a0
    80004470:	b7e5                	j	80004458 <namex+0x42>
      iunlockput(ip);
    80004472:	8552                	mv	a0,s4
    80004474:	00000097          	auipc	ra,0x0
    80004478:	c4c080e7          	jalr	-948(ra) # 800040c0 <iunlockput>
      return 0;
    8000447c:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    8000447e:	8552                	mv	a0,s4
    80004480:	60e6                	ld	ra,88(sp)
    80004482:	6446                	ld	s0,80(sp)
    80004484:	64a6                	ld	s1,72(sp)
    80004486:	6906                	ld	s2,64(sp)
    80004488:	79e2                	ld	s3,56(sp)
    8000448a:	7a42                	ld	s4,48(sp)
    8000448c:	7aa2                	ld	s5,40(sp)
    8000448e:	7b02                	ld	s6,32(sp)
    80004490:	6be2                	ld	s7,24(sp)
    80004492:	6c42                	ld	s8,16(sp)
    80004494:	6ca2                	ld	s9,8(sp)
    80004496:	6125                	addi	sp,sp,96
    80004498:	8082                	ret
      iunlock(ip);
    8000449a:	8552                	mv	a0,s4
    8000449c:	00000097          	auipc	ra,0x0
    800044a0:	a84080e7          	jalr	-1404(ra) # 80003f20 <iunlock>
      return ip;
    800044a4:	bfe9                	j	8000447e <namex+0x68>
      iunlockput(ip);
    800044a6:	8552                	mv	a0,s4
    800044a8:	00000097          	auipc	ra,0x0
    800044ac:	c18080e7          	jalr	-1000(ra) # 800040c0 <iunlockput>
      return 0;
    800044b0:	8a4e                	mv	s4,s3
    800044b2:	b7f1                	j	8000447e <namex+0x68>
  len = path - s;
    800044b4:	40998633          	sub	a2,s3,s1
    800044b8:	00060c9b          	sext.w	s9,a2
  if(len >= DIRSIZ)
    800044bc:	099c5863          	bge	s8,s9,8000454c <namex+0x136>
    memmove(name, s, DIRSIZ);
    800044c0:	4639                	li	a2,14
    800044c2:	85a6                	mv	a1,s1
    800044c4:	8556                	mv	a0,s5
    800044c6:	ffffd097          	auipc	ra,0xffffd
    800044ca:	8ca080e7          	jalr	-1846(ra) # 80000d90 <memmove>
    800044ce:	84ce                	mv	s1,s3
  while(*path == '/')
    800044d0:	0004c783          	lbu	a5,0(s1)
    800044d4:	01279763          	bne	a5,s2,800044e2 <namex+0xcc>
    path++;
    800044d8:	0485                	addi	s1,s1,1
  while(*path == '/')
    800044da:	0004c783          	lbu	a5,0(s1)
    800044de:	ff278de3          	beq	a5,s2,800044d8 <namex+0xc2>
    ilock(ip);
    800044e2:	8552                	mv	a0,s4
    800044e4:	00000097          	auipc	ra,0x0
    800044e8:	976080e7          	jalr	-1674(ra) # 80003e5a <ilock>
    if(ip->type != T_DIR){
    800044ec:	044a1783          	lh	a5,68(s4)
    800044f0:	f97791e3          	bne	a5,s7,80004472 <namex+0x5c>
    if(nameiparent && *path == '\0'){
    800044f4:	000b0563          	beqz	s6,800044fe <namex+0xe8>
    800044f8:	0004c783          	lbu	a5,0(s1)
    800044fc:	dfd9                	beqz	a5,8000449a <namex+0x84>
    if((next = dirlookup(ip, name, 0)) == 0){
    800044fe:	4601                	li	a2,0
    80004500:	85d6                	mv	a1,s5
    80004502:	8552                	mv	a0,s4
    80004504:	00000097          	auipc	ra,0x0
    80004508:	e62080e7          	jalr	-414(ra) # 80004366 <dirlookup>
    8000450c:	89aa                	mv	s3,a0
    8000450e:	dd41                	beqz	a0,800044a6 <namex+0x90>
    iunlockput(ip);
    80004510:	8552                	mv	a0,s4
    80004512:	00000097          	auipc	ra,0x0
    80004516:	bae080e7          	jalr	-1106(ra) # 800040c0 <iunlockput>
    ip = next;
    8000451a:	8a4e                	mv	s4,s3
  while(*path == '/')
    8000451c:	0004c783          	lbu	a5,0(s1)
    80004520:	01279763          	bne	a5,s2,8000452e <namex+0x118>
    path++;
    80004524:	0485                	addi	s1,s1,1
  while(*path == '/')
    80004526:	0004c783          	lbu	a5,0(s1)
    8000452a:	ff278de3          	beq	a5,s2,80004524 <namex+0x10e>
  if(*path == 0)
    8000452e:	cb9d                	beqz	a5,80004564 <namex+0x14e>
  while(*path != '/' && *path != 0)
    80004530:	0004c783          	lbu	a5,0(s1)
    80004534:	89a6                	mv	s3,s1
  len = path - s;
    80004536:	4c81                	li	s9,0
    80004538:	4601                	li	a2,0
  while(*path != '/' && *path != 0)
    8000453a:	01278963          	beq	a5,s2,8000454c <namex+0x136>
    8000453e:	dbbd                	beqz	a5,800044b4 <namex+0x9e>
    path++;
    80004540:	0985                	addi	s3,s3,1
  while(*path != '/' && *path != 0)
    80004542:	0009c783          	lbu	a5,0(s3)
    80004546:	ff279ce3          	bne	a5,s2,8000453e <namex+0x128>
    8000454a:	b7ad                	j	800044b4 <namex+0x9e>
    memmove(name, s, len);
    8000454c:	2601                	sext.w	a2,a2
    8000454e:	85a6                	mv	a1,s1
    80004550:	8556                	mv	a0,s5
    80004552:	ffffd097          	auipc	ra,0xffffd
    80004556:	83e080e7          	jalr	-1986(ra) # 80000d90 <memmove>
    name[len] = 0;
    8000455a:	9cd6                	add	s9,s9,s5
    8000455c:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    80004560:	84ce                	mv	s1,s3
    80004562:	b7bd                	j	800044d0 <namex+0xba>
  if(nameiparent){
    80004564:	f00b0de3          	beqz	s6,8000447e <namex+0x68>
    iput(ip);
    80004568:	8552                	mv	a0,s4
    8000456a:	00000097          	auipc	ra,0x0
    8000456e:	aae080e7          	jalr	-1362(ra) # 80004018 <iput>
    return 0;
    80004572:	4a01                	li	s4,0
    80004574:	b729                	j	8000447e <namex+0x68>

0000000080004576 <dirlink>:
{
    80004576:	7139                	addi	sp,sp,-64
    80004578:	fc06                	sd	ra,56(sp)
    8000457a:	f822                	sd	s0,48(sp)
    8000457c:	f04a                	sd	s2,32(sp)
    8000457e:	ec4e                	sd	s3,24(sp)
    80004580:	e852                	sd	s4,16(sp)
    80004582:	0080                	addi	s0,sp,64
    80004584:	892a                	mv	s2,a0
    80004586:	8a2e                	mv	s4,a1
    80004588:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    8000458a:	4601                	li	a2,0
    8000458c:	00000097          	auipc	ra,0x0
    80004590:	dda080e7          	jalr	-550(ra) # 80004366 <dirlookup>
    80004594:	ed25                	bnez	a0,8000460c <dirlink+0x96>
    80004596:	f426                	sd	s1,40(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    80004598:	04c92483          	lw	s1,76(s2)
    8000459c:	c49d                	beqz	s1,800045ca <dirlink+0x54>
    8000459e:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800045a0:	4741                	li	a4,16
    800045a2:	86a6                	mv	a3,s1
    800045a4:	fc040613          	addi	a2,s0,-64
    800045a8:	4581                	li	a1,0
    800045aa:	854a                	mv	a0,s2
    800045ac:	00000097          	auipc	ra,0x0
    800045b0:	b66080e7          	jalr	-1178(ra) # 80004112 <readi>
    800045b4:	47c1                	li	a5,16
    800045b6:	06f51163          	bne	a0,a5,80004618 <dirlink+0xa2>
    if(de.inum == 0)
    800045ba:	fc045783          	lhu	a5,-64(s0)
    800045be:	c791                	beqz	a5,800045ca <dirlink+0x54>
  for(off = 0; off < dp->size; off += sizeof(de)){
    800045c0:	24c1                	addiw	s1,s1,16
    800045c2:	04c92783          	lw	a5,76(s2)
    800045c6:	fcf4ede3          	bltu	s1,a5,800045a0 <dirlink+0x2a>
  strncpy(de.name, name, DIRSIZ);
    800045ca:	4639                	li	a2,14
    800045cc:	85d2                	mv	a1,s4
    800045ce:	fc240513          	addi	a0,s0,-62
    800045d2:	ffffd097          	auipc	ra,0xffffd
    800045d6:	868080e7          	jalr	-1944(ra) # 80000e3a <strncpy>
  de.inum = inum;
    800045da:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800045de:	4741                	li	a4,16
    800045e0:	86a6                	mv	a3,s1
    800045e2:	fc040613          	addi	a2,s0,-64
    800045e6:	4581                	li	a1,0
    800045e8:	854a                	mv	a0,s2
    800045ea:	00000097          	auipc	ra,0x0
    800045ee:	c38080e7          	jalr	-968(ra) # 80004222 <writei>
    800045f2:	1541                	addi	a0,a0,-16
    800045f4:	00a03533          	snez	a0,a0
    800045f8:	40a00533          	neg	a0,a0
    800045fc:	74a2                	ld	s1,40(sp)
}
    800045fe:	70e2                	ld	ra,56(sp)
    80004600:	7442                	ld	s0,48(sp)
    80004602:	7902                	ld	s2,32(sp)
    80004604:	69e2                	ld	s3,24(sp)
    80004606:	6a42                	ld	s4,16(sp)
    80004608:	6121                	addi	sp,sp,64
    8000460a:	8082                	ret
    iput(ip);
    8000460c:	00000097          	auipc	ra,0x0
    80004610:	a0c080e7          	jalr	-1524(ra) # 80004018 <iput>
    return -1;
    80004614:	557d                	li	a0,-1
    80004616:	b7e5                	j	800045fe <dirlink+0x88>
      panic("dirlink read");
    80004618:	00004517          	auipc	a0,0x4
    8000461c:	ff850513          	addi	a0,a0,-8 # 80008610 <etext+0x610>
    80004620:	ffffc097          	auipc	ra,0xffffc
    80004624:	f40080e7          	jalr	-192(ra) # 80000560 <panic>

0000000080004628 <namei>:

struct inode*
namei(char *path)
{
    80004628:	1101                	addi	sp,sp,-32
    8000462a:	ec06                	sd	ra,24(sp)
    8000462c:	e822                	sd	s0,16(sp)
    8000462e:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80004630:	fe040613          	addi	a2,s0,-32
    80004634:	4581                	li	a1,0
    80004636:	00000097          	auipc	ra,0x0
    8000463a:	de0080e7          	jalr	-544(ra) # 80004416 <namex>
}
    8000463e:	60e2                	ld	ra,24(sp)
    80004640:	6442                	ld	s0,16(sp)
    80004642:	6105                	addi	sp,sp,32
    80004644:	8082                	ret

0000000080004646 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80004646:	1141                	addi	sp,sp,-16
    80004648:	e406                	sd	ra,8(sp)
    8000464a:	e022                	sd	s0,0(sp)
    8000464c:	0800                	addi	s0,sp,16
    8000464e:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80004650:	4585                	li	a1,1
    80004652:	00000097          	auipc	ra,0x0
    80004656:	dc4080e7          	jalr	-572(ra) # 80004416 <namex>
}
    8000465a:	60a2                	ld	ra,8(sp)
    8000465c:	6402                	ld	s0,0(sp)
    8000465e:	0141                	addi	sp,sp,16
    80004660:	8082                	ret

0000000080004662 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80004662:	1101                	addi	sp,sp,-32
    80004664:	ec06                	sd	ra,24(sp)
    80004666:	e822                	sd	s0,16(sp)
    80004668:	e426                	sd	s1,8(sp)
    8000466a:	e04a                	sd	s2,0(sp)
    8000466c:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    8000466e:	00022917          	auipc	s2,0x22
    80004672:	2e290913          	addi	s2,s2,738 # 80026950 <log>
    80004676:	01892583          	lw	a1,24(s2)
    8000467a:	02892503          	lw	a0,40(s2)
    8000467e:	fffff097          	auipc	ra,0xfffff
    80004682:	fa8080e7          	jalr	-88(ra) # 80003626 <bread>
    80004686:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80004688:	02c92603          	lw	a2,44(s2)
    8000468c:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    8000468e:	00c05f63          	blez	a2,800046ac <write_head+0x4a>
    80004692:	00022717          	auipc	a4,0x22
    80004696:	2ee70713          	addi	a4,a4,750 # 80026980 <log+0x30>
    8000469a:	87aa                	mv	a5,a0
    8000469c:	060a                	slli	a2,a2,0x2
    8000469e:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    800046a0:	4314                	lw	a3,0(a4)
    800046a2:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    800046a4:	0711                	addi	a4,a4,4
    800046a6:	0791                	addi	a5,a5,4
    800046a8:	fec79ce3          	bne	a5,a2,800046a0 <write_head+0x3e>
  }
  bwrite(buf);
    800046ac:	8526                	mv	a0,s1
    800046ae:	fffff097          	auipc	ra,0xfffff
    800046b2:	06a080e7          	jalr	106(ra) # 80003718 <bwrite>
  brelse(buf);
    800046b6:	8526                	mv	a0,s1
    800046b8:	fffff097          	auipc	ra,0xfffff
    800046bc:	09e080e7          	jalr	158(ra) # 80003756 <brelse>
}
    800046c0:	60e2                	ld	ra,24(sp)
    800046c2:	6442                	ld	s0,16(sp)
    800046c4:	64a2                	ld	s1,8(sp)
    800046c6:	6902                	ld	s2,0(sp)
    800046c8:	6105                	addi	sp,sp,32
    800046ca:	8082                	ret

00000000800046cc <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    800046cc:	00022797          	auipc	a5,0x22
    800046d0:	2b07a783          	lw	a5,688(a5) # 8002697c <log+0x2c>
    800046d4:	0af05d63          	blez	a5,8000478e <install_trans+0xc2>
{
    800046d8:	7139                	addi	sp,sp,-64
    800046da:	fc06                	sd	ra,56(sp)
    800046dc:	f822                	sd	s0,48(sp)
    800046de:	f426                	sd	s1,40(sp)
    800046e0:	f04a                	sd	s2,32(sp)
    800046e2:	ec4e                	sd	s3,24(sp)
    800046e4:	e852                	sd	s4,16(sp)
    800046e6:	e456                	sd	s5,8(sp)
    800046e8:	e05a                	sd	s6,0(sp)
    800046ea:	0080                	addi	s0,sp,64
    800046ec:	8b2a                	mv	s6,a0
    800046ee:	00022a97          	auipc	s5,0x22
    800046f2:	292a8a93          	addi	s5,s5,658 # 80026980 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    800046f6:	4a01                	li	s4,0
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    800046f8:	00022997          	auipc	s3,0x22
    800046fc:	25898993          	addi	s3,s3,600 # 80026950 <log>
    80004700:	a00d                	j	80004722 <install_trans+0x56>
    brelse(lbuf);
    80004702:	854a                	mv	a0,s2
    80004704:	fffff097          	auipc	ra,0xfffff
    80004708:	052080e7          	jalr	82(ra) # 80003756 <brelse>
    brelse(dbuf);
    8000470c:	8526                	mv	a0,s1
    8000470e:	fffff097          	auipc	ra,0xfffff
    80004712:	048080e7          	jalr	72(ra) # 80003756 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80004716:	2a05                	addiw	s4,s4,1
    80004718:	0a91                	addi	s5,s5,4
    8000471a:	02c9a783          	lw	a5,44(s3)
    8000471e:	04fa5e63          	bge	s4,a5,8000477a <install_trans+0xae>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80004722:	0189a583          	lw	a1,24(s3)
    80004726:	014585bb          	addw	a1,a1,s4
    8000472a:	2585                	addiw	a1,a1,1
    8000472c:	0289a503          	lw	a0,40(s3)
    80004730:	fffff097          	auipc	ra,0xfffff
    80004734:	ef6080e7          	jalr	-266(ra) # 80003626 <bread>
    80004738:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    8000473a:	000aa583          	lw	a1,0(s5)
    8000473e:	0289a503          	lw	a0,40(s3)
    80004742:	fffff097          	auipc	ra,0xfffff
    80004746:	ee4080e7          	jalr	-284(ra) # 80003626 <bread>
    8000474a:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    8000474c:	40000613          	li	a2,1024
    80004750:	05890593          	addi	a1,s2,88
    80004754:	05850513          	addi	a0,a0,88
    80004758:	ffffc097          	auipc	ra,0xffffc
    8000475c:	638080e7          	jalr	1592(ra) # 80000d90 <memmove>
    bwrite(dbuf);  // write dst to disk
    80004760:	8526                	mv	a0,s1
    80004762:	fffff097          	auipc	ra,0xfffff
    80004766:	fb6080e7          	jalr	-74(ra) # 80003718 <bwrite>
    if(recovering == 0)
    8000476a:	f80b1ce3          	bnez	s6,80004702 <install_trans+0x36>
      bunpin(dbuf);
    8000476e:	8526                	mv	a0,s1
    80004770:	fffff097          	auipc	ra,0xfffff
    80004774:	0be080e7          	jalr	190(ra) # 8000382e <bunpin>
    80004778:	b769                	j	80004702 <install_trans+0x36>
}
    8000477a:	70e2                	ld	ra,56(sp)
    8000477c:	7442                	ld	s0,48(sp)
    8000477e:	74a2                	ld	s1,40(sp)
    80004780:	7902                	ld	s2,32(sp)
    80004782:	69e2                	ld	s3,24(sp)
    80004784:	6a42                	ld	s4,16(sp)
    80004786:	6aa2                	ld	s5,8(sp)
    80004788:	6b02                	ld	s6,0(sp)
    8000478a:	6121                	addi	sp,sp,64
    8000478c:	8082                	ret
    8000478e:	8082                	ret

0000000080004790 <initlog>:
{
    80004790:	7179                	addi	sp,sp,-48
    80004792:	f406                	sd	ra,40(sp)
    80004794:	f022                	sd	s0,32(sp)
    80004796:	ec26                	sd	s1,24(sp)
    80004798:	e84a                	sd	s2,16(sp)
    8000479a:	e44e                	sd	s3,8(sp)
    8000479c:	1800                	addi	s0,sp,48
    8000479e:	892a                	mv	s2,a0
    800047a0:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    800047a2:	00022497          	auipc	s1,0x22
    800047a6:	1ae48493          	addi	s1,s1,430 # 80026950 <log>
    800047aa:	00004597          	auipc	a1,0x4
    800047ae:	e7658593          	addi	a1,a1,-394 # 80008620 <etext+0x620>
    800047b2:	8526                	mv	a0,s1
    800047b4:	ffffc097          	auipc	ra,0xffffc
    800047b8:	3f4080e7          	jalr	1012(ra) # 80000ba8 <initlock>
  log.start = sb->logstart;
    800047bc:	0149a583          	lw	a1,20(s3)
    800047c0:	cc8c                	sw	a1,24(s1)
  log.size = sb->nlog;
    800047c2:	0109a783          	lw	a5,16(s3)
    800047c6:	ccdc                	sw	a5,28(s1)
  log.dev = dev;
    800047c8:	0324a423          	sw	s2,40(s1)
  struct buf *buf = bread(log.dev, log.start);
    800047cc:	854a                	mv	a0,s2
    800047ce:	fffff097          	auipc	ra,0xfffff
    800047d2:	e58080e7          	jalr	-424(ra) # 80003626 <bread>
  log.lh.n = lh->n;
    800047d6:	4d30                	lw	a2,88(a0)
    800047d8:	d4d0                	sw	a2,44(s1)
  for (i = 0; i < log.lh.n; i++) {
    800047da:	00c05f63          	blez	a2,800047f8 <initlog+0x68>
    800047de:	87aa                	mv	a5,a0
    800047e0:	00022717          	auipc	a4,0x22
    800047e4:	1a070713          	addi	a4,a4,416 # 80026980 <log+0x30>
    800047e8:	060a                	slli	a2,a2,0x2
    800047ea:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    800047ec:	4ff4                	lw	a3,92(a5)
    800047ee:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    800047f0:	0791                	addi	a5,a5,4
    800047f2:	0711                	addi	a4,a4,4
    800047f4:	fec79ce3          	bne	a5,a2,800047ec <initlog+0x5c>
  brelse(buf);
    800047f8:	fffff097          	auipc	ra,0xfffff
    800047fc:	f5e080e7          	jalr	-162(ra) # 80003756 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80004800:	4505                	li	a0,1
    80004802:	00000097          	auipc	ra,0x0
    80004806:	eca080e7          	jalr	-310(ra) # 800046cc <install_trans>
  log.lh.n = 0;
    8000480a:	00022797          	auipc	a5,0x22
    8000480e:	1607a923          	sw	zero,370(a5) # 8002697c <log+0x2c>
  write_head(); // clear the log
    80004812:	00000097          	auipc	ra,0x0
    80004816:	e50080e7          	jalr	-432(ra) # 80004662 <write_head>
}
    8000481a:	70a2                	ld	ra,40(sp)
    8000481c:	7402                	ld	s0,32(sp)
    8000481e:	64e2                	ld	s1,24(sp)
    80004820:	6942                	ld	s2,16(sp)
    80004822:	69a2                	ld	s3,8(sp)
    80004824:	6145                	addi	sp,sp,48
    80004826:	8082                	ret

0000000080004828 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80004828:	1101                	addi	sp,sp,-32
    8000482a:	ec06                	sd	ra,24(sp)
    8000482c:	e822                	sd	s0,16(sp)
    8000482e:	e426                	sd	s1,8(sp)
    80004830:	e04a                	sd	s2,0(sp)
    80004832:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80004834:	00022517          	auipc	a0,0x22
    80004838:	11c50513          	addi	a0,a0,284 # 80026950 <log>
    8000483c:	ffffc097          	auipc	ra,0xffffc
    80004840:	3fc080e7          	jalr	1020(ra) # 80000c38 <acquire>
  while(1){
    if(log.committing){
    80004844:	00022497          	auipc	s1,0x22
    80004848:	10c48493          	addi	s1,s1,268 # 80026950 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    8000484c:	4979                	li	s2,30
    8000484e:	a039                	j	8000485c <begin_op+0x34>
      sleep(&log, &log.lock);
    80004850:	85a6                	mv	a1,s1
    80004852:	8526                	mv	a0,s1
    80004854:	ffffe097          	auipc	ra,0xffffe
    80004858:	aa0080e7          	jalr	-1376(ra) # 800022f4 <sleep>
    if(log.committing){
    8000485c:	50dc                	lw	a5,36(s1)
    8000485e:	fbed                	bnez	a5,80004850 <begin_op+0x28>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    80004860:	5098                	lw	a4,32(s1)
    80004862:	2705                	addiw	a4,a4,1
    80004864:	0027179b          	slliw	a5,a4,0x2
    80004868:	9fb9                	addw	a5,a5,a4
    8000486a:	0017979b          	slliw	a5,a5,0x1
    8000486e:	54d4                	lw	a3,44(s1)
    80004870:	9fb5                	addw	a5,a5,a3
    80004872:	00f95963          	bge	s2,a5,80004884 <begin_op+0x5c>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80004876:	85a6                	mv	a1,s1
    80004878:	8526                	mv	a0,s1
    8000487a:	ffffe097          	auipc	ra,0xffffe
    8000487e:	a7a080e7          	jalr	-1414(ra) # 800022f4 <sleep>
    80004882:	bfe9                	j	8000485c <begin_op+0x34>
    } else {
      log.outstanding += 1;
    80004884:	00022517          	auipc	a0,0x22
    80004888:	0cc50513          	addi	a0,a0,204 # 80026950 <log>
    8000488c:	d118                	sw	a4,32(a0)
      release(&log.lock);
    8000488e:	ffffc097          	auipc	ra,0xffffc
    80004892:	45e080e7          	jalr	1118(ra) # 80000cec <release>
      break;
    }
  }
}
    80004896:	60e2                	ld	ra,24(sp)
    80004898:	6442                	ld	s0,16(sp)
    8000489a:	64a2                	ld	s1,8(sp)
    8000489c:	6902                	ld	s2,0(sp)
    8000489e:	6105                	addi	sp,sp,32
    800048a0:	8082                	ret

00000000800048a2 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    800048a2:	7139                	addi	sp,sp,-64
    800048a4:	fc06                	sd	ra,56(sp)
    800048a6:	f822                	sd	s0,48(sp)
    800048a8:	f426                	sd	s1,40(sp)
    800048aa:	f04a                	sd	s2,32(sp)
    800048ac:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    800048ae:	00022497          	auipc	s1,0x22
    800048b2:	0a248493          	addi	s1,s1,162 # 80026950 <log>
    800048b6:	8526                	mv	a0,s1
    800048b8:	ffffc097          	auipc	ra,0xffffc
    800048bc:	380080e7          	jalr	896(ra) # 80000c38 <acquire>
  log.outstanding -= 1;
    800048c0:	509c                	lw	a5,32(s1)
    800048c2:	37fd                	addiw	a5,a5,-1
    800048c4:	0007891b          	sext.w	s2,a5
    800048c8:	d09c                	sw	a5,32(s1)
  if(log.committing)
    800048ca:	50dc                	lw	a5,36(s1)
    800048cc:	e7b9                	bnez	a5,8000491a <end_op+0x78>
    panic("log.committing");
  if(log.outstanding == 0){
    800048ce:	06091163          	bnez	s2,80004930 <end_op+0x8e>
    do_commit = 1;
    log.committing = 1;
    800048d2:	00022497          	auipc	s1,0x22
    800048d6:	07e48493          	addi	s1,s1,126 # 80026950 <log>
    800048da:	4785                	li	a5,1
    800048dc:	d0dc                	sw	a5,36(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    800048de:	8526                	mv	a0,s1
    800048e0:	ffffc097          	auipc	ra,0xffffc
    800048e4:	40c080e7          	jalr	1036(ra) # 80000cec <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    800048e8:	54dc                	lw	a5,44(s1)
    800048ea:	06f04763          	bgtz	a5,80004958 <end_op+0xb6>
    acquire(&log.lock);
    800048ee:	00022497          	auipc	s1,0x22
    800048f2:	06248493          	addi	s1,s1,98 # 80026950 <log>
    800048f6:	8526                	mv	a0,s1
    800048f8:	ffffc097          	auipc	ra,0xffffc
    800048fc:	340080e7          	jalr	832(ra) # 80000c38 <acquire>
    log.committing = 0;
    80004900:	0204a223          	sw	zero,36(s1)
    wakeup(&log);
    80004904:	8526                	mv	a0,s1
    80004906:	ffffe097          	auipc	ra,0xffffe
    8000490a:	a52080e7          	jalr	-1454(ra) # 80002358 <wakeup>
    release(&log.lock);
    8000490e:	8526                	mv	a0,s1
    80004910:	ffffc097          	auipc	ra,0xffffc
    80004914:	3dc080e7          	jalr	988(ra) # 80000cec <release>
}
    80004918:	a815                	j	8000494c <end_op+0xaa>
    8000491a:	ec4e                	sd	s3,24(sp)
    8000491c:	e852                	sd	s4,16(sp)
    8000491e:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80004920:	00004517          	auipc	a0,0x4
    80004924:	d0850513          	addi	a0,a0,-760 # 80008628 <etext+0x628>
    80004928:	ffffc097          	auipc	ra,0xffffc
    8000492c:	c38080e7          	jalr	-968(ra) # 80000560 <panic>
    wakeup(&log);
    80004930:	00022497          	auipc	s1,0x22
    80004934:	02048493          	addi	s1,s1,32 # 80026950 <log>
    80004938:	8526                	mv	a0,s1
    8000493a:	ffffe097          	auipc	ra,0xffffe
    8000493e:	a1e080e7          	jalr	-1506(ra) # 80002358 <wakeup>
  release(&log.lock);
    80004942:	8526                	mv	a0,s1
    80004944:	ffffc097          	auipc	ra,0xffffc
    80004948:	3a8080e7          	jalr	936(ra) # 80000cec <release>
}
    8000494c:	70e2                	ld	ra,56(sp)
    8000494e:	7442                	ld	s0,48(sp)
    80004950:	74a2                	ld	s1,40(sp)
    80004952:	7902                	ld	s2,32(sp)
    80004954:	6121                	addi	sp,sp,64
    80004956:	8082                	ret
    80004958:	ec4e                	sd	s3,24(sp)
    8000495a:	e852                	sd	s4,16(sp)
    8000495c:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    8000495e:	00022a97          	auipc	s5,0x22
    80004962:	022a8a93          	addi	s5,s5,34 # 80026980 <log+0x30>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80004966:	00022a17          	auipc	s4,0x22
    8000496a:	feaa0a13          	addi	s4,s4,-22 # 80026950 <log>
    8000496e:	018a2583          	lw	a1,24(s4)
    80004972:	012585bb          	addw	a1,a1,s2
    80004976:	2585                	addiw	a1,a1,1
    80004978:	028a2503          	lw	a0,40(s4)
    8000497c:	fffff097          	auipc	ra,0xfffff
    80004980:	caa080e7          	jalr	-854(ra) # 80003626 <bread>
    80004984:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80004986:	000aa583          	lw	a1,0(s5)
    8000498a:	028a2503          	lw	a0,40(s4)
    8000498e:	fffff097          	auipc	ra,0xfffff
    80004992:	c98080e7          	jalr	-872(ra) # 80003626 <bread>
    80004996:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80004998:	40000613          	li	a2,1024
    8000499c:	05850593          	addi	a1,a0,88
    800049a0:	05848513          	addi	a0,s1,88
    800049a4:	ffffc097          	auipc	ra,0xffffc
    800049a8:	3ec080e7          	jalr	1004(ra) # 80000d90 <memmove>
    bwrite(to);  // write the log
    800049ac:	8526                	mv	a0,s1
    800049ae:	fffff097          	auipc	ra,0xfffff
    800049b2:	d6a080e7          	jalr	-662(ra) # 80003718 <bwrite>
    brelse(from);
    800049b6:	854e                	mv	a0,s3
    800049b8:	fffff097          	auipc	ra,0xfffff
    800049bc:	d9e080e7          	jalr	-610(ra) # 80003756 <brelse>
    brelse(to);
    800049c0:	8526                	mv	a0,s1
    800049c2:	fffff097          	auipc	ra,0xfffff
    800049c6:	d94080e7          	jalr	-620(ra) # 80003756 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800049ca:	2905                	addiw	s2,s2,1
    800049cc:	0a91                	addi	s5,s5,4
    800049ce:	02ca2783          	lw	a5,44(s4)
    800049d2:	f8f94ee3          	blt	s2,a5,8000496e <end_op+0xcc>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    800049d6:	00000097          	auipc	ra,0x0
    800049da:	c8c080e7          	jalr	-884(ra) # 80004662 <write_head>
    install_trans(0); // Now install writes to home locations
    800049de:	4501                	li	a0,0
    800049e0:	00000097          	auipc	ra,0x0
    800049e4:	cec080e7          	jalr	-788(ra) # 800046cc <install_trans>
    log.lh.n = 0;
    800049e8:	00022797          	auipc	a5,0x22
    800049ec:	f807aa23          	sw	zero,-108(a5) # 8002697c <log+0x2c>
    write_head();    // Erase the transaction from the log
    800049f0:	00000097          	auipc	ra,0x0
    800049f4:	c72080e7          	jalr	-910(ra) # 80004662 <write_head>
    800049f8:	69e2                	ld	s3,24(sp)
    800049fa:	6a42                	ld	s4,16(sp)
    800049fc:	6aa2                	ld	s5,8(sp)
    800049fe:	bdc5                	j	800048ee <end_op+0x4c>

0000000080004a00 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80004a00:	1101                	addi	sp,sp,-32
    80004a02:	ec06                	sd	ra,24(sp)
    80004a04:	e822                	sd	s0,16(sp)
    80004a06:	e426                	sd	s1,8(sp)
    80004a08:	e04a                	sd	s2,0(sp)
    80004a0a:	1000                	addi	s0,sp,32
    80004a0c:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80004a0e:	00022917          	auipc	s2,0x22
    80004a12:	f4290913          	addi	s2,s2,-190 # 80026950 <log>
    80004a16:	854a                	mv	a0,s2
    80004a18:	ffffc097          	auipc	ra,0xffffc
    80004a1c:	220080e7          	jalr	544(ra) # 80000c38 <acquire>
  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
    80004a20:	02c92603          	lw	a2,44(s2)
    80004a24:	47f5                	li	a5,29
    80004a26:	06c7c563          	blt	a5,a2,80004a90 <log_write+0x90>
    80004a2a:	00022797          	auipc	a5,0x22
    80004a2e:	f427a783          	lw	a5,-190(a5) # 8002696c <log+0x1c>
    80004a32:	37fd                	addiw	a5,a5,-1
    80004a34:	04f65e63          	bge	a2,a5,80004a90 <log_write+0x90>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80004a38:	00022797          	auipc	a5,0x22
    80004a3c:	f387a783          	lw	a5,-200(a5) # 80026970 <log+0x20>
    80004a40:	06f05063          	blez	a5,80004aa0 <log_write+0xa0>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80004a44:	4781                	li	a5,0
    80004a46:	06c05563          	blez	a2,80004ab0 <log_write+0xb0>
    if (log.lh.block[i] == b->blockno)   // log absorption
    80004a4a:	44cc                	lw	a1,12(s1)
    80004a4c:	00022717          	auipc	a4,0x22
    80004a50:	f3470713          	addi	a4,a4,-204 # 80026980 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    80004a54:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    80004a56:	4314                	lw	a3,0(a4)
    80004a58:	04b68c63          	beq	a3,a1,80004ab0 <log_write+0xb0>
  for (i = 0; i < log.lh.n; i++) {
    80004a5c:	2785                	addiw	a5,a5,1
    80004a5e:	0711                	addi	a4,a4,4
    80004a60:	fef61be3          	bne	a2,a5,80004a56 <log_write+0x56>
      break;
  }
  log.lh.block[i] = b->blockno;
    80004a64:	0621                	addi	a2,a2,8
    80004a66:	060a                	slli	a2,a2,0x2
    80004a68:	00022797          	auipc	a5,0x22
    80004a6c:	ee878793          	addi	a5,a5,-280 # 80026950 <log>
    80004a70:	97b2                	add	a5,a5,a2
    80004a72:	44d8                	lw	a4,12(s1)
    80004a74:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    80004a76:	8526                	mv	a0,s1
    80004a78:	fffff097          	auipc	ra,0xfffff
    80004a7c:	d7a080e7          	jalr	-646(ra) # 800037f2 <bpin>
    log.lh.n++;
    80004a80:	00022717          	auipc	a4,0x22
    80004a84:	ed070713          	addi	a4,a4,-304 # 80026950 <log>
    80004a88:	575c                	lw	a5,44(a4)
    80004a8a:	2785                	addiw	a5,a5,1
    80004a8c:	d75c                	sw	a5,44(a4)
    80004a8e:	a82d                	j	80004ac8 <log_write+0xc8>
    panic("too big a transaction");
    80004a90:	00004517          	auipc	a0,0x4
    80004a94:	ba850513          	addi	a0,a0,-1112 # 80008638 <etext+0x638>
    80004a98:	ffffc097          	auipc	ra,0xffffc
    80004a9c:	ac8080e7          	jalr	-1336(ra) # 80000560 <panic>
    panic("log_write outside of trans");
    80004aa0:	00004517          	auipc	a0,0x4
    80004aa4:	bb050513          	addi	a0,a0,-1104 # 80008650 <etext+0x650>
    80004aa8:	ffffc097          	auipc	ra,0xffffc
    80004aac:	ab8080e7          	jalr	-1352(ra) # 80000560 <panic>
  log.lh.block[i] = b->blockno;
    80004ab0:	00878693          	addi	a3,a5,8
    80004ab4:	068a                	slli	a3,a3,0x2
    80004ab6:	00022717          	auipc	a4,0x22
    80004aba:	e9a70713          	addi	a4,a4,-358 # 80026950 <log>
    80004abe:	9736                	add	a4,a4,a3
    80004ac0:	44d4                	lw	a3,12(s1)
    80004ac2:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) {  // Add new block to log?
    80004ac4:	faf609e3          	beq	a2,a5,80004a76 <log_write+0x76>
  }
  release(&log.lock);
    80004ac8:	00022517          	auipc	a0,0x22
    80004acc:	e8850513          	addi	a0,a0,-376 # 80026950 <log>
    80004ad0:	ffffc097          	auipc	ra,0xffffc
    80004ad4:	21c080e7          	jalr	540(ra) # 80000cec <release>
}
    80004ad8:	60e2                	ld	ra,24(sp)
    80004ada:	6442                	ld	s0,16(sp)
    80004adc:	64a2                	ld	s1,8(sp)
    80004ade:	6902                	ld	s2,0(sp)
    80004ae0:	6105                	addi	sp,sp,32
    80004ae2:	8082                	ret

0000000080004ae4 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80004ae4:	1101                	addi	sp,sp,-32
    80004ae6:	ec06                	sd	ra,24(sp)
    80004ae8:	e822                	sd	s0,16(sp)
    80004aea:	e426                	sd	s1,8(sp)
    80004aec:	e04a                	sd	s2,0(sp)
    80004aee:	1000                	addi	s0,sp,32
    80004af0:	84aa                	mv	s1,a0
    80004af2:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80004af4:	00004597          	auipc	a1,0x4
    80004af8:	b7c58593          	addi	a1,a1,-1156 # 80008670 <etext+0x670>
    80004afc:	0521                	addi	a0,a0,8
    80004afe:	ffffc097          	auipc	ra,0xffffc
    80004b02:	0aa080e7          	jalr	170(ra) # 80000ba8 <initlock>
  lk->name = name;
    80004b06:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80004b0a:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004b0e:	0204a423          	sw	zero,40(s1)
}
    80004b12:	60e2                	ld	ra,24(sp)
    80004b14:	6442                	ld	s0,16(sp)
    80004b16:	64a2                	ld	s1,8(sp)
    80004b18:	6902                	ld	s2,0(sp)
    80004b1a:	6105                	addi	sp,sp,32
    80004b1c:	8082                	ret

0000000080004b1e <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80004b1e:	1101                	addi	sp,sp,-32
    80004b20:	ec06                	sd	ra,24(sp)
    80004b22:	e822                	sd	s0,16(sp)
    80004b24:	e426                	sd	s1,8(sp)
    80004b26:	e04a                	sd	s2,0(sp)
    80004b28:	1000                	addi	s0,sp,32
    80004b2a:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004b2c:	00850913          	addi	s2,a0,8
    80004b30:	854a                	mv	a0,s2
    80004b32:	ffffc097          	auipc	ra,0xffffc
    80004b36:	106080e7          	jalr	262(ra) # 80000c38 <acquire>
  while (lk->locked) {
    80004b3a:	409c                	lw	a5,0(s1)
    80004b3c:	cb89                	beqz	a5,80004b4e <acquiresleep+0x30>
    sleep(lk, &lk->lk);
    80004b3e:	85ca                	mv	a1,s2
    80004b40:	8526                	mv	a0,s1
    80004b42:	ffffd097          	auipc	ra,0xffffd
    80004b46:	7b2080e7          	jalr	1970(ra) # 800022f4 <sleep>
  while (lk->locked) {
    80004b4a:	409c                	lw	a5,0(s1)
    80004b4c:	fbed                	bnez	a5,80004b3e <acquiresleep+0x20>
  }
  lk->locked = 1;
    80004b4e:	4785                	li	a5,1
    80004b50:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80004b52:	ffffd097          	auipc	ra,0xffffd
    80004b56:	f24080e7          	jalr	-220(ra) # 80001a76 <myproc>
    80004b5a:	591c                	lw	a5,48(a0)
    80004b5c:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80004b5e:	854a                	mv	a0,s2
    80004b60:	ffffc097          	auipc	ra,0xffffc
    80004b64:	18c080e7          	jalr	396(ra) # 80000cec <release>
}
    80004b68:	60e2                	ld	ra,24(sp)
    80004b6a:	6442                	ld	s0,16(sp)
    80004b6c:	64a2                	ld	s1,8(sp)
    80004b6e:	6902                	ld	s2,0(sp)
    80004b70:	6105                	addi	sp,sp,32
    80004b72:	8082                	ret

0000000080004b74 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80004b74:	1101                	addi	sp,sp,-32
    80004b76:	ec06                	sd	ra,24(sp)
    80004b78:	e822                	sd	s0,16(sp)
    80004b7a:	e426                	sd	s1,8(sp)
    80004b7c:	e04a                	sd	s2,0(sp)
    80004b7e:	1000                	addi	s0,sp,32
    80004b80:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004b82:	00850913          	addi	s2,a0,8
    80004b86:	854a                	mv	a0,s2
    80004b88:	ffffc097          	auipc	ra,0xffffc
    80004b8c:	0b0080e7          	jalr	176(ra) # 80000c38 <acquire>
  lk->locked = 0;
    80004b90:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004b94:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80004b98:	8526                	mv	a0,s1
    80004b9a:	ffffd097          	auipc	ra,0xffffd
    80004b9e:	7be080e7          	jalr	1982(ra) # 80002358 <wakeup>
  release(&lk->lk);
    80004ba2:	854a                	mv	a0,s2
    80004ba4:	ffffc097          	auipc	ra,0xffffc
    80004ba8:	148080e7          	jalr	328(ra) # 80000cec <release>
}
    80004bac:	60e2                	ld	ra,24(sp)
    80004bae:	6442                	ld	s0,16(sp)
    80004bb0:	64a2                	ld	s1,8(sp)
    80004bb2:	6902                	ld	s2,0(sp)
    80004bb4:	6105                	addi	sp,sp,32
    80004bb6:	8082                	ret

0000000080004bb8 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80004bb8:	7179                	addi	sp,sp,-48
    80004bba:	f406                	sd	ra,40(sp)
    80004bbc:	f022                	sd	s0,32(sp)
    80004bbe:	ec26                	sd	s1,24(sp)
    80004bc0:	e84a                	sd	s2,16(sp)
    80004bc2:	1800                	addi	s0,sp,48
    80004bc4:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    80004bc6:	00850913          	addi	s2,a0,8
    80004bca:	854a                	mv	a0,s2
    80004bcc:	ffffc097          	auipc	ra,0xffffc
    80004bd0:	06c080e7          	jalr	108(ra) # 80000c38 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004bd4:	409c                	lw	a5,0(s1)
    80004bd6:	ef91                	bnez	a5,80004bf2 <holdingsleep+0x3a>
    80004bd8:	4481                	li	s1,0
  release(&lk->lk);
    80004bda:	854a                	mv	a0,s2
    80004bdc:	ffffc097          	auipc	ra,0xffffc
    80004be0:	110080e7          	jalr	272(ra) # 80000cec <release>
  return r;
}
    80004be4:	8526                	mv	a0,s1
    80004be6:	70a2                	ld	ra,40(sp)
    80004be8:	7402                	ld	s0,32(sp)
    80004bea:	64e2                	ld	s1,24(sp)
    80004bec:	6942                	ld	s2,16(sp)
    80004bee:	6145                	addi	sp,sp,48
    80004bf0:	8082                	ret
    80004bf2:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    80004bf4:	0284a983          	lw	s3,40(s1)
    80004bf8:	ffffd097          	auipc	ra,0xffffd
    80004bfc:	e7e080e7          	jalr	-386(ra) # 80001a76 <myproc>
    80004c00:	5904                	lw	s1,48(a0)
    80004c02:	413484b3          	sub	s1,s1,s3
    80004c06:	0014b493          	seqz	s1,s1
    80004c0a:	69a2                	ld	s3,8(sp)
    80004c0c:	b7f9                	j	80004bda <holdingsleep+0x22>

0000000080004c0e <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004c0e:	1141                	addi	sp,sp,-16
    80004c10:	e406                	sd	ra,8(sp)
    80004c12:	e022                	sd	s0,0(sp)
    80004c14:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80004c16:	00004597          	auipc	a1,0x4
    80004c1a:	a6a58593          	addi	a1,a1,-1430 # 80008680 <etext+0x680>
    80004c1e:	00022517          	auipc	a0,0x22
    80004c22:	e7a50513          	addi	a0,a0,-390 # 80026a98 <ftable>
    80004c26:	ffffc097          	auipc	ra,0xffffc
    80004c2a:	f82080e7          	jalr	-126(ra) # 80000ba8 <initlock>
}
    80004c2e:	60a2                	ld	ra,8(sp)
    80004c30:	6402                	ld	s0,0(sp)
    80004c32:	0141                	addi	sp,sp,16
    80004c34:	8082                	ret

0000000080004c36 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    80004c36:	1101                	addi	sp,sp,-32
    80004c38:	ec06                	sd	ra,24(sp)
    80004c3a:	e822                	sd	s0,16(sp)
    80004c3c:	e426                	sd	s1,8(sp)
    80004c3e:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80004c40:	00022517          	auipc	a0,0x22
    80004c44:	e5850513          	addi	a0,a0,-424 # 80026a98 <ftable>
    80004c48:	ffffc097          	auipc	ra,0xffffc
    80004c4c:	ff0080e7          	jalr	-16(ra) # 80000c38 <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80004c50:	00022497          	auipc	s1,0x22
    80004c54:	e6048493          	addi	s1,s1,-416 # 80026ab0 <ftable+0x18>
    80004c58:	00023717          	auipc	a4,0x23
    80004c5c:	df870713          	addi	a4,a4,-520 # 80027a50 <disk>
    if(f->ref == 0){
    80004c60:	40dc                	lw	a5,4(s1)
    80004c62:	cf99                	beqz	a5,80004c80 <filealloc+0x4a>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80004c64:	02848493          	addi	s1,s1,40
    80004c68:	fee49ce3          	bne	s1,a4,80004c60 <filealloc+0x2a>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80004c6c:	00022517          	auipc	a0,0x22
    80004c70:	e2c50513          	addi	a0,a0,-468 # 80026a98 <ftable>
    80004c74:	ffffc097          	auipc	ra,0xffffc
    80004c78:	078080e7          	jalr	120(ra) # 80000cec <release>
  return 0;
    80004c7c:	4481                	li	s1,0
    80004c7e:	a819                	j	80004c94 <filealloc+0x5e>
      f->ref = 1;
    80004c80:	4785                	li	a5,1
    80004c82:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    80004c84:	00022517          	auipc	a0,0x22
    80004c88:	e1450513          	addi	a0,a0,-492 # 80026a98 <ftable>
    80004c8c:	ffffc097          	auipc	ra,0xffffc
    80004c90:	060080e7          	jalr	96(ra) # 80000cec <release>
}
    80004c94:	8526                	mv	a0,s1
    80004c96:	60e2                	ld	ra,24(sp)
    80004c98:	6442                	ld	s0,16(sp)
    80004c9a:	64a2                	ld	s1,8(sp)
    80004c9c:	6105                	addi	sp,sp,32
    80004c9e:	8082                	ret

0000000080004ca0 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    80004ca0:	1101                	addi	sp,sp,-32
    80004ca2:	ec06                	sd	ra,24(sp)
    80004ca4:	e822                	sd	s0,16(sp)
    80004ca6:	e426                	sd	s1,8(sp)
    80004ca8:	1000                	addi	s0,sp,32
    80004caa:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80004cac:	00022517          	auipc	a0,0x22
    80004cb0:	dec50513          	addi	a0,a0,-532 # 80026a98 <ftable>
    80004cb4:	ffffc097          	auipc	ra,0xffffc
    80004cb8:	f84080e7          	jalr	-124(ra) # 80000c38 <acquire>
  if(f->ref < 1)
    80004cbc:	40dc                	lw	a5,4(s1)
    80004cbe:	02f05263          	blez	a5,80004ce2 <filedup+0x42>
    panic("filedup");
  f->ref++;
    80004cc2:	2785                	addiw	a5,a5,1
    80004cc4:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80004cc6:	00022517          	auipc	a0,0x22
    80004cca:	dd250513          	addi	a0,a0,-558 # 80026a98 <ftable>
    80004cce:	ffffc097          	auipc	ra,0xffffc
    80004cd2:	01e080e7          	jalr	30(ra) # 80000cec <release>
  return f;
}
    80004cd6:	8526                	mv	a0,s1
    80004cd8:	60e2                	ld	ra,24(sp)
    80004cda:	6442                	ld	s0,16(sp)
    80004cdc:	64a2                	ld	s1,8(sp)
    80004cde:	6105                	addi	sp,sp,32
    80004ce0:	8082                	ret
    panic("filedup");
    80004ce2:	00004517          	auipc	a0,0x4
    80004ce6:	9a650513          	addi	a0,a0,-1626 # 80008688 <etext+0x688>
    80004cea:	ffffc097          	auipc	ra,0xffffc
    80004cee:	876080e7          	jalr	-1930(ra) # 80000560 <panic>

0000000080004cf2 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80004cf2:	7139                	addi	sp,sp,-64
    80004cf4:	fc06                	sd	ra,56(sp)
    80004cf6:	f822                	sd	s0,48(sp)
    80004cf8:	f426                	sd	s1,40(sp)
    80004cfa:	0080                	addi	s0,sp,64
    80004cfc:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80004cfe:	00022517          	auipc	a0,0x22
    80004d02:	d9a50513          	addi	a0,a0,-614 # 80026a98 <ftable>
    80004d06:	ffffc097          	auipc	ra,0xffffc
    80004d0a:	f32080e7          	jalr	-206(ra) # 80000c38 <acquire>
  if(f->ref < 1)
    80004d0e:	40dc                	lw	a5,4(s1)
    80004d10:	04f05c63          	blez	a5,80004d68 <fileclose+0x76>
    panic("fileclose");
  if(--f->ref > 0){
    80004d14:	37fd                	addiw	a5,a5,-1
    80004d16:	0007871b          	sext.w	a4,a5
    80004d1a:	c0dc                	sw	a5,4(s1)
    80004d1c:	06e04263          	bgtz	a4,80004d80 <fileclose+0x8e>
    80004d20:	f04a                	sd	s2,32(sp)
    80004d22:	ec4e                	sd	s3,24(sp)
    80004d24:	e852                	sd	s4,16(sp)
    80004d26:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80004d28:	0004a903          	lw	s2,0(s1)
    80004d2c:	0094ca83          	lbu	s5,9(s1)
    80004d30:	0104ba03          	ld	s4,16(s1)
    80004d34:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    80004d38:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80004d3c:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004d40:	00022517          	auipc	a0,0x22
    80004d44:	d5850513          	addi	a0,a0,-680 # 80026a98 <ftable>
    80004d48:	ffffc097          	auipc	ra,0xffffc
    80004d4c:	fa4080e7          	jalr	-92(ra) # 80000cec <release>

  if(ff.type == FD_PIPE){
    80004d50:	4785                	li	a5,1
    80004d52:	04f90463          	beq	s2,a5,80004d9a <fileclose+0xa8>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    80004d56:	3979                	addiw	s2,s2,-2
    80004d58:	4785                	li	a5,1
    80004d5a:	0527fb63          	bgeu	a5,s2,80004db0 <fileclose+0xbe>
    80004d5e:	7902                	ld	s2,32(sp)
    80004d60:	69e2                	ld	s3,24(sp)
    80004d62:	6a42                	ld	s4,16(sp)
    80004d64:	6aa2                	ld	s5,8(sp)
    80004d66:	a02d                	j	80004d90 <fileclose+0x9e>
    80004d68:	f04a                	sd	s2,32(sp)
    80004d6a:	ec4e                	sd	s3,24(sp)
    80004d6c:	e852                	sd	s4,16(sp)
    80004d6e:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80004d70:	00004517          	auipc	a0,0x4
    80004d74:	92050513          	addi	a0,a0,-1760 # 80008690 <etext+0x690>
    80004d78:	ffffb097          	auipc	ra,0xffffb
    80004d7c:	7e8080e7          	jalr	2024(ra) # 80000560 <panic>
    release(&ftable.lock);
    80004d80:	00022517          	auipc	a0,0x22
    80004d84:	d1850513          	addi	a0,a0,-744 # 80026a98 <ftable>
    80004d88:	ffffc097          	auipc	ra,0xffffc
    80004d8c:	f64080e7          	jalr	-156(ra) # 80000cec <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    80004d90:	70e2                	ld	ra,56(sp)
    80004d92:	7442                	ld	s0,48(sp)
    80004d94:	74a2                	ld	s1,40(sp)
    80004d96:	6121                	addi	sp,sp,64
    80004d98:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80004d9a:	85d6                	mv	a1,s5
    80004d9c:	8552                	mv	a0,s4
    80004d9e:	00000097          	auipc	ra,0x0
    80004da2:	3a2080e7          	jalr	930(ra) # 80005140 <pipeclose>
    80004da6:	7902                	ld	s2,32(sp)
    80004da8:	69e2                	ld	s3,24(sp)
    80004daa:	6a42                	ld	s4,16(sp)
    80004dac:	6aa2                	ld	s5,8(sp)
    80004dae:	b7cd                	j	80004d90 <fileclose+0x9e>
    begin_op();
    80004db0:	00000097          	auipc	ra,0x0
    80004db4:	a78080e7          	jalr	-1416(ra) # 80004828 <begin_op>
    iput(ff.ip);
    80004db8:	854e                	mv	a0,s3
    80004dba:	fffff097          	auipc	ra,0xfffff
    80004dbe:	25e080e7          	jalr	606(ra) # 80004018 <iput>
    end_op();
    80004dc2:	00000097          	auipc	ra,0x0
    80004dc6:	ae0080e7          	jalr	-1312(ra) # 800048a2 <end_op>
    80004dca:	7902                	ld	s2,32(sp)
    80004dcc:	69e2                	ld	s3,24(sp)
    80004dce:	6a42                	ld	s4,16(sp)
    80004dd0:	6aa2                	ld	s5,8(sp)
    80004dd2:	bf7d                	j	80004d90 <fileclose+0x9e>

0000000080004dd4 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    80004dd4:	715d                	addi	sp,sp,-80
    80004dd6:	e486                	sd	ra,72(sp)
    80004dd8:	e0a2                	sd	s0,64(sp)
    80004dda:	fc26                	sd	s1,56(sp)
    80004ddc:	f44e                	sd	s3,40(sp)
    80004dde:	0880                	addi	s0,sp,80
    80004de0:	84aa                	mv	s1,a0
    80004de2:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    80004de4:	ffffd097          	auipc	ra,0xffffd
    80004de8:	c92080e7          	jalr	-878(ra) # 80001a76 <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    80004dec:	409c                	lw	a5,0(s1)
    80004dee:	37f9                	addiw	a5,a5,-2
    80004df0:	4705                	li	a4,1
    80004df2:	04f76863          	bltu	a4,a5,80004e42 <filestat+0x6e>
    80004df6:	f84a                	sd	s2,48(sp)
    80004df8:	892a                	mv	s2,a0
    ilock(f->ip);
    80004dfa:	6c88                	ld	a0,24(s1)
    80004dfc:	fffff097          	auipc	ra,0xfffff
    80004e00:	05e080e7          	jalr	94(ra) # 80003e5a <ilock>
    stati(f->ip, &st);
    80004e04:	fb840593          	addi	a1,s0,-72
    80004e08:	6c88                	ld	a0,24(s1)
    80004e0a:	fffff097          	auipc	ra,0xfffff
    80004e0e:	2de080e7          	jalr	734(ra) # 800040e8 <stati>
    iunlock(f->ip);
    80004e12:	6c88                	ld	a0,24(s1)
    80004e14:	fffff097          	auipc	ra,0xfffff
    80004e18:	10c080e7          	jalr	268(ra) # 80003f20 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    80004e1c:	46e1                	li	a3,24
    80004e1e:	fb840613          	addi	a2,s0,-72
    80004e22:	85ce                	mv	a1,s3
    80004e24:	05093503          	ld	a0,80(s2)
    80004e28:	ffffd097          	auipc	ra,0xffffd
    80004e2c:	8ba080e7          	jalr	-1862(ra) # 800016e2 <copyout>
    80004e30:	41f5551b          	sraiw	a0,a0,0x1f
    80004e34:	7942                	ld	s2,48(sp)
      return -1;
    return 0;
  }
  return -1;
}
    80004e36:	60a6                	ld	ra,72(sp)
    80004e38:	6406                	ld	s0,64(sp)
    80004e3a:	74e2                	ld	s1,56(sp)
    80004e3c:	79a2                	ld	s3,40(sp)
    80004e3e:	6161                	addi	sp,sp,80
    80004e40:	8082                	ret
  return -1;
    80004e42:	557d                	li	a0,-1
    80004e44:	bfcd                	j	80004e36 <filestat+0x62>

0000000080004e46 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004e46:	7179                	addi	sp,sp,-48
    80004e48:	f406                	sd	ra,40(sp)
    80004e4a:	f022                	sd	s0,32(sp)
    80004e4c:	e84a                	sd	s2,16(sp)
    80004e4e:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    80004e50:	00854783          	lbu	a5,8(a0)
    80004e54:	cbc5                	beqz	a5,80004f04 <fileread+0xbe>
    80004e56:	ec26                	sd	s1,24(sp)
    80004e58:	e44e                	sd	s3,8(sp)
    80004e5a:	84aa                	mv	s1,a0
    80004e5c:	89ae                	mv	s3,a1
    80004e5e:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    80004e60:	411c                	lw	a5,0(a0)
    80004e62:	4705                	li	a4,1
    80004e64:	04e78963          	beq	a5,a4,80004eb6 <fileread+0x70>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004e68:	470d                	li	a4,3
    80004e6a:	04e78f63          	beq	a5,a4,80004ec8 <fileread+0x82>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    80004e6e:	4709                	li	a4,2
    80004e70:	08e79263          	bne	a5,a4,80004ef4 <fileread+0xae>
    ilock(f->ip);
    80004e74:	6d08                	ld	a0,24(a0)
    80004e76:	fffff097          	auipc	ra,0xfffff
    80004e7a:	fe4080e7          	jalr	-28(ra) # 80003e5a <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004e7e:	874a                	mv	a4,s2
    80004e80:	5094                	lw	a3,32(s1)
    80004e82:	864e                	mv	a2,s3
    80004e84:	4585                	li	a1,1
    80004e86:	6c88                	ld	a0,24(s1)
    80004e88:	fffff097          	auipc	ra,0xfffff
    80004e8c:	28a080e7          	jalr	650(ra) # 80004112 <readi>
    80004e90:	892a                	mv	s2,a0
    80004e92:	00a05563          	blez	a0,80004e9c <fileread+0x56>
      f->off += r;
    80004e96:	509c                	lw	a5,32(s1)
    80004e98:	9fa9                	addw	a5,a5,a0
    80004e9a:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004e9c:	6c88                	ld	a0,24(s1)
    80004e9e:	fffff097          	auipc	ra,0xfffff
    80004ea2:	082080e7          	jalr	130(ra) # 80003f20 <iunlock>
    80004ea6:	64e2                	ld	s1,24(sp)
    80004ea8:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80004eaa:	854a                	mv	a0,s2
    80004eac:	70a2                	ld	ra,40(sp)
    80004eae:	7402                	ld	s0,32(sp)
    80004eb0:	6942                	ld	s2,16(sp)
    80004eb2:	6145                	addi	sp,sp,48
    80004eb4:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004eb6:	6908                	ld	a0,16(a0)
    80004eb8:	00000097          	auipc	ra,0x0
    80004ebc:	400080e7          	jalr	1024(ra) # 800052b8 <piperead>
    80004ec0:	892a                	mv	s2,a0
    80004ec2:	64e2                	ld	s1,24(sp)
    80004ec4:	69a2                	ld	s3,8(sp)
    80004ec6:	b7d5                	j	80004eaa <fileread+0x64>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004ec8:	02451783          	lh	a5,36(a0)
    80004ecc:	03079693          	slli	a3,a5,0x30
    80004ed0:	92c1                	srli	a3,a3,0x30
    80004ed2:	4725                	li	a4,9
    80004ed4:	02d76a63          	bltu	a4,a3,80004f08 <fileread+0xc2>
    80004ed8:	0792                	slli	a5,a5,0x4
    80004eda:	00022717          	auipc	a4,0x22
    80004ede:	b1e70713          	addi	a4,a4,-1250 # 800269f8 <devsw>
    80004ee2:	97ba                	add	a5,a5,a4
    80004ee4:	639c                	ld	a5,0(a5)
    80004ee6:	c78d                	beqz	a5,80004f10 <fileread+0xca>
    r = devsw[f->major].read(1, addr, n);
    80004ee8:	4505                	li	a0,1
    80004eea:	9782                	jalr	a5
    80004eec:	892a                	mv	s2,a0
    80004eee:	64e2                	ld	s1,24(sp)
    80004ef0:	69a2                	ld	s3,8(sp)
    80004ef2:	bf65                	j	80004eaa <fileread+0x64>
    panic("fileread");
    80004ef4:	00003517          	auipc	a0,0x3
    80004ef8:	7ac50513          	addi	a0,a0,1964 # 800086a0 <etext+0x6a0>
    80004efc:	ffffb097          	auipc	ra,0xffffb
    80004f00:	664080e7          	jalr	1636(ra) # 80000560 <panic>
    return -1;
    80004f04:	597d                	li	s2,-1
    80004f06:	b755                	j	80004eaa <fileread+0x64>
      return -1;
    80004f08:	597d                	li	s2,-1
    80004f0a:	64e2                	ld	s1,24(sp)
    80004f0c:	69a2                	ld	s3,8(sp)
    80004f0e:	bf71                	j	80004eaa <fileread+0x64>
    80004f10:	597d                	li	s2,-1
    80004f12:	64e2                	ld	s1,24(sp)
    80004f14:	69a2                	ld	s3,8(sp)
    80004f16:	bf51                	j	80004eaa <fileread+0x64>

0000000080004f18 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    80004f18:	00954783          	lbu	a5,9(a0)
    80004f1c:	12078963          	beqz	a5,8000504e <filewrite+0x136>
{
    80004f20:	715d                	addi	sp,sp,-80
    80004f22:	e486                	sd	ra,72(sp)
    80004f24:	e0a2                	sd	s0,64(sp)
    80004f26:	f84a                	sd	s2,48(sp)
    80004f28:	f052                	sd	s4,32(sp)
    80004f2a:	e85a                	sd	s6,16(sp)
    80004f2c:	0880                	addi	s0,sp,80
    80004f2e:	892a                	mv	s2,a0
    80004f30:	8b2e                	mv	s6,a1
    80004f32:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    80004f34:	411c                	lw	a5,0(a0)
    80004f36:	4705                	li	a4,1
    80004f38:	02e78763          	beq	a5,a4,80004f66 <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004f3c:	470d                	li	a4,3
    80004f3e:	02e78a63          	beq	a5,a4,80004f72 <filewrite+0x5a>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    80004f42:	4709                	li	a4,2
    80004f44:	0ee79863          	bne	a5,a4,80005034 <filewrite+0x11c>
    80004f48:	f44e                	sd	s3,40(sp)
    // and 2 blocks of slop for non-aligned writes.
    // this really belongs lower down, since writei()
    // might be writing a device like the console.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    80004f4a:	0cc05463          	blez	a2,80005012 <filewrite+0xfa>
    80004f4e:	fc26                	sd	s1,56(sp)
    80004f50:	ec56                	sd	s5,24(sp)
    80004f52:	e45e                	sd	s7,8(sp)
    80004f54:	e062                	sd	s8,0(sp)
    int i = 0;
    80004f56:	4981                	li	s3,0
      int n1 = n - i;
      if(n1 > max)
    80004f58:	6b85                	lui	s7,0x1
    80004f5a:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80004f5e:	6c05                	lui	s8,0x1
    80004f60:	c00c0c1b          	addiw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    80004f64:	a851                	j	80004ff8 <filewrite+0xe0>
    ret = pipewrite(f->pipe, addr, n);
    80004f66:	6908                	ld	a0,16(a0)
    80004f68:	00000097          	auipc	ra,0x0
    80004f6c:	248080e7          	jalr	584(ra) # 800051b0 <pipewrite>
    80004f70:	a85d                	j	80005026 <filewrite+0x10e>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004f72:	02451783          	lh	a5,36(a0)
    80004f76:	03079693          	slli	a3,a5,0x30
    80004f7a:	92c1                	srli	a3,a3,0x30
    80004f7c:	4725                	li	a4,9
    80004f7e:	0cd76a63          	bltu	a4,a3,80005052 <filewrite+0x13a>
    80004f82:	0792                	slli	a5,a5,0x4
    80004f84:	00022717          	auipc	a4,0x22
    80004f88:	a7470713          	addi	a4,a4,-1420 # 800269f8 <devsw>
    80004f8c:	97ba                	add	a5,a5,a4
    80004f8e:	679c                	ld	a5,8(a5)
    80004f90:	c3f9                	beqz	a5,80005056 <filewrite+0x13e>
    ret = devsw[f->major].write(1, addr, n);
    80004f92:	4505                	li	a0,1
    80004f94:	9782                	jalr	a5
    80004f96:	a841                	j	80005026 <filewrite+0x10e>
      if(n1 > max)
    80004f98:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    80004f9c:	00000097          	auipc	ra,0x0
    80004fa0:	88c080e7          	jalr	-1908(ra) # 80004828 <begin_op>
      ilock(f->ip);
    80004fa4:	01893503          	ld	a0,24(s2)
    80004fa8:	fffff097          	auipc	ra,0xfffff
    80004fac:	eb2080e7          	jalr	-334(ra) # 80003e5a <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004fb0:	8756                	mv	a4,s5
    80004fb2:	02092683          	lw	a3,32(s2)
    80004fb6:	01698633          	add	a2,s3,s6
    80004fba:	4585                	li	a1,1
    80004fbc:	01893503          	ld	a0,24(s2)
    80004fc0:	fffff097          	auipc	ra,0xfffff
    80004fc4:	262080e7          	jalr	610(ra) # 80004222 <writei>
    80004fc8:	84aa                	mv	s1,a0
    80004fca:	00a05763          	blez	a0,80004fd8 <filewrite+0xc0>
        f->off += r;
    80004fce:	02092783          	lw	a5,32(s2)
    80004fd2:	9fa9                	addw	a5,a5,a0
    80004fd4:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004fd8:	01893503          	ld	a0,24(s2)
    80004fdc:	fffff097          	auipc	ra,0xfffff
    80004fe0:	f44080e7          	jalr	-188(ra) # 80003f20 <iunlock>
      end_op();
    80004fe4:	00000097          	auipc	ra,0x0
    80004fe8:	8be080e7          	jalr	-1858(ra) # 800048a2 <end_op>

      if(r != n1){
    80004fec:	029a9563          	bne	s5,s1,80005016 <filewrite+0xfe>
        // error from writei
        break;
      }
      i += r;
    80004ff0:	013489bb          	addw	s3,s1,s3
    while(i < n){
    80004ff4:	0149da63          	bge	s3,s4,80005008 <filewrite+0xf0>
      int n1 = n - i;
    80004ff8:	413a04bb          	subw	s1,s4,s3
      if(n1 > max)
    80004ffc:	0004879b          	sext.w	a5,s1
    80005000:	f8fbdce3          	bge	s7,a5,80004f98 <filewrite+0x80>
    80005004:	84e2                	mv	s1,s8
    80005006:	bf49                	j	80004f98 <filewrite+0x80>
    80005008:	74e2                	ld	s1,56(sp)
    8000500a:	6ae2                	ld	s5,24(sp)
    8000500c:	6ba2                	ld	s7,8(sp)
    8000500e:	6c02                	ld	s8,0(sp)
    80005010:	a039                	j	8000501e <filewrite+0x106>
    int i = 0;
    80005012:	4981                	li	s3,0
    80005014:	a029                	j	8000501e <filewrite+0x106>
    80005016:	74e2                	ld	s1,56(sp)
    80005018:	6ae2                	ld	s5,24(sp)
    8000501a:	6ba2                	ld	s7,8(sp)
    8000501c:	6c02                	ld	s8,0(sp)
    }
    ret = (i == n ? n : -1);
    8000501e:	033a1e63          	bne	s4,s3,8000505a <filewrite+0x142>
    80005022:	8552                	mv	a0,s4
    80005024:	79a2                	ld	s3,40(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80005026:	60a6                	ld	ra,72(sp)
    80005028:	6406                	ld	s0,64(sp)
    8000502a:	7942                	ld	s2,48(sp)
    8000502c:	7a02                	ld	s4,32(sp)
    8000502e:	6b42                	ld	s6,16(sp)
    80005030:	6161                	addi	sp,sp,80
    80005032:	8082                	ret
    80005034:	fc26                	sd	s1,56(sp)
    80005036:	f44e                	sd	s3,40(sp)
    80005038:	ec56                	sd	s5,24(sp)
    8000503a:	e45e                	sd	s7,8(sp)
    8000503c:	e062                	sd	s8,0(sp)
    panic("filewrite");
    8000503e:	00003517          	auipc	a0,0x3
    80005042:	67250513          	addi	a0,a0,1650 # 800086b0 <etext+0x6b0>
    80005046:	ffffb097          	auipc	ra,0xffffb
    8000504a:	51a080e7          	jalr	1306(ra) # 80000560 <panic>
    return -1;
    8000504e:	557d                	li	a0,-1
}
    80005050:	8082                	ret
      return -1;
    80005052:	557d                	li	a0,-1
    80005054:	bfc9                	j	80005026 <filewrite+0x10e>
    80005056:	557d                	li	a0,-1
    80005058:	b7f9                	j	80005026 <filewrite+0x10e>
    ret = (i == n ? n : -1);
    8000505a:	557d                	li	a0,-1
    8000505c:	79a2                	ld	s3,40(sp)
    8000505e:	b7e1                	j	80005026 <filewrite+0x10e>

0000000080005060 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80005060:	7179                	addi	sp,sp,-48
    80005062:	f406                	sd	ra,40(sp)
    80005064:	f022                	sd	s0,32(sp)
    80005066:	ec26                	sd	s1,24(sp)
    80005068:	e052                	sd	s4,0(sp)
    8000506a:	1800                	addi	s0,sp,48
    8000506c:	84aa                	mv	s1,a0
    8000506e:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80005070:	0005b023          	sd	zero,0(a1)
    80005074:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80005078:	00000097          	auipc	ra,0x0
    8000507c:	bbe080e7          	jalr	-1090(ra) # 80004c36 <filealloc>
    80005080:	e088                	sd	a0,0(s1)
    80005082:	cd49                	beqz	a0,8000511c <pipealloc+0xbc>
    80005084:	00000097          	auipc	ra,0x0
    80005088:	bb2080e7          	jalr	-1102(ra) # 80004c36 <filealloc>
    8000508c:	00aa3023          	sd	a0,0(s4)
    80005090:	c141                	beqz	a0,80005110 <pipealloc+0xb0>
    80005092:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    80005094:	ffffc097          	auipc	ra,0xffffc
    80005098:	ab4080e7          	jalr	-1356(ra) # 80000b48 <kalloc>
    8000509c:	892a                	mv	s2,a0
    8000509e:	c13d                	beqz	a0,80005104 <pipealloc+0xa4>
    800050a0:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    800050a2:	4985                	li	s3,1
    800050a4:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    800050a8:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    800050ac:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    800050b0:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    800050b4:	00003597          	auipc	a1,0x3
    800050b8:	3a458593          	addi	a1,a1,932 # 80008458 <etext+0x458>
    800050bc:	ffffc097          	auipc	ra,0xffffc
    800050c0:	aec080e7          	jalr	-1300(ra) # 80000ba8 <initlock>
  (*f0)->type = FD_PIPE;
    800050c4:	609c                	ld	a5,0(s1)
    800050c6:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    800050ca:	609c                	ld	a5,0(s1)
    800050cc:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    800050d0:	609c                	ld	a5,0(s1)
    800050d2:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    800050d6:	609c                	ld	a5,0(s1)
    800050d8:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    800050dc:	000a3783          	ld	a5,0(s4)
    800050e0:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    800050e4:	000a3783          	ld	a5,0(s4)
    800050e8:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    800050ec:	000a3783          	ld	a5,0(s4)
    800050f0:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    800050f4:	000a3783          	ld	a5,0(s4)
    800050f8:	0127b823          	sd	s2,16(a5)
  return 0;
    800050fc:	4501                	li	a0,0
    800050fe:	6942                	ld	s2,16(sp)
    80005100:	69a2                	ld	s3,8(sp)
    80005102:	a03d                	j	80005130 <pipealloc+0xd0>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    80005104:	6088                	ld	a0,0(s1)
    80005106:	c119                	beqz	a0,8000510c <pipealloc+0xac>
    80005108:	6942                	ld	s2,16(sp)
    8000510a:	a029                	j	80005114 <pipealloc+0xb4>
    8000510c:	6942                	ld	s2,16(sp)
    8000510e:	a039                	j	8000511c <pipealloc+0xbc>
    80005110:	6088                	ld	a0,0(s1)
    80005112:	c50d                	beqz	a0,8000513c <pipealloc+0xdc>
    fileclose(*f0);
    80005114:	00000097          	auipc	ra,0x0
    80005118:	bde080e7          	jalr	-1058(ra) # 80004cf2 <fileclose>
  if(*f1)
    8000511c:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80005120:	557d                	li	a0,-1
  if(*f1)
    80005122:	c799                	beqz	a5,80005130 <pipealloc+0xd0>
    fileclose(*f1);
    80005124:	853e                	mv	a0,a5
    80005126:	00000097          	auipc	ra,0x0
    8000512a:	bcc080e7          	jalr	-1076(ra) # 80004cf2 <fileclose>
  return -1;
    8000512e:	557d                	li	a0,-1
}
    80005130:	70a2                	ld	ra,40(sp)
    80005132:	7402                	ld	s0,32(sp)
    80005134:	64e2                	ld	s1,24(sp)
    80005136:	6a02                	ld	s4,0(sp)
    80005138:	6145                	addi	sp,sp,48
    8000513a:	8082                	ret
  return -1;
    8000513c:	557d                	li	a0,-1
    8000513e:	bfcd                	j	80005130 <pipealloc+0xd0>

0000000080005140 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80005140:	1101                	addi	sp,sp,-32
    80005142:	ec06                	sd	ra,24(sp)
    80005144:	e822                	sd	s0,16(sp)
    80005146:	e426                	sd	s1,8(sp)
    80005148:	e04a                	sd	s2,0(sp)
    8000514a:	1000                	addi	s0,sp,32
    8000514c:	84aa                	mv	s1,a0
    8000514e:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80005150:	ffffc097          	auipc	ra,0xffffc
    80005154:	ae8080e7          	jalr	-1304(ra) # 80000c38 <acquire>
  if(writable){
    80005158:	02090d63          	beqz	s2,80005192 <pipeclose+0x52>
    pi->writeopen = 0;
    8000515c:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80005160:	21848513          	addi	a0,s1,536
    80005164:	ffffd097          	auipc	ra,0xffffd
    80005168:	1f4080e7          	jalr	500(ra) # 80002358 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    8000516c:	2204b783          	ld	a5,544(s1)
    80005170:	eb95                	bnez	a5,800051a4 <pipeclose+0x64>
    release(&pi->lock);
    80005172:	8526                	mv	a0,s1
    80005174:	ffffc097          	auipc	ra,0xffffc
    80005178:	b78080e7          	jalr	-1160(ra) # 80000cec <release>
    kfree((char*)pi);
    8000517c:	8526                	mv	a0,s1
    8000517e:	ffffc097          	auipc	ra,0xffffc
    80005182:	8cc080e7          	jalr	-1844(ra) # 80000a4a <kfree>
  } else
    release(&pi->lock);
}
    80005186:	60e2                	ld	ra,24(sp)
    80005188:	6442                	ld	s0,16(sp)
    8000518a:	64a2                	ld	s1,8(sp)
    8000518c:	6902                	ld	s2,0(sp)
    8000518e:	6105                	addi	sp,sp,32
    80005190:	8082                	ret
    pi->readopen = 0;
    80005192:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80005196:	21c48513          	addi	a0,s1,540
    8000519a:	ffffd097          	auipc	ra,0xffffd
    8000519e:	1be080e7          	jalr	446(ra) # 80002358 <wakeup>
    800051a2:	b7e9                	j	8000516c <pipeclose+0x2c>
    release(&pi->lock);
    800051a4:	8526                	mv	a0,s1
    800051a6:	ffffc097          	auipc	ra,0xffffc
    800051aa:	b46080e7          	jalr	-1210(ra) # 80000cec <release>
}
    800051ae:	bfe1                	j	80005186 <pipeclose+0x46>

00000000800051b0 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    800051b0:	711d                	addi	sp,sp,-96
    800051b2:	ec86                	sd	ra,88(sp)
    800051b4:	e8a2                	sd	s0,80(sp)
    800051b6:	e4a6                	sd	s1,72(sp)
    800051b8:	e0ca                	sd	s2,64(sp)
    800051ba:	fc4e                	sd	s3,56(sp)
    800051bc:	f852                	sd	s4,48(sp)
    800051be:	f456                	sd	s5,40(sp)
    800051c0:	1080                	addi	s0,sp,96
    800051c2:	84aa                	mv	s1,a0
    800051c4:	8aae                	mv	s5,a1
    800051c6:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    800051c8:	ffffd097          	auipc	ra,0xffffd
    800051cc:	8ae080e7          	jalr	-1874(ra) # 80001a76 <myproc>
    800051d0:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    800051d2:	8526                	mv	a0,s1
    800051d4:	ffffc097          	auipc	ra,0xffffc
    800051d8:	a64080e7          	jalr	-1436(ra) # 80000c38 <acquire>
  while(i < n){
    800051dc:	0d405863          	blez	s4,800052ac <pipewrite+0xfc>
    800051e0:	f05a                	sd	s6,32(sp)
    800051e2:	ec5e                	sd	s7,24(sp)
    800051e4:	e862                	sd	s8,16(sp)
  int i = 0;
    800051e6:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    800051e8:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    800051ea:	21848c13          	addi	s8,s1,536
      sleep(&pi->nwrite, &pi->lock);
    800051ee:	21c48b93          	addi	s7,s1,540
    800051f2:	a089                	j	80005234 <pipewrite+0x84>
      release(&pi->lock);
    800051f4:	8526                	mv	a0,s1
    800051f6:	ffffc097          	auipc	ra,0xffffc
    800051fa:	af6080e7          	jalr	-1290(ra) # 80000cec <release>
      return -1;
    800051fe:	597d                	li	s2,-1
    80005200:	7b02                	ld	s6,32(sp)
    80005202:	6be2                	ld	s7,24(sp)
    80005204:	6c42                	ld	s8,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80005206:	854a                	mv	a0,s2
    80005208:	60e6                	ld	ra,88(sp)
    8000520a:	6446                	ld	s0,80(sp)
    8000520c:	64a6                	ld	s1,72(sp)
    8000520e:	6906                	ld	s2,64(sp)
    80005210:	79e2                	ld	s3,56(sp)
    80005212:	7a42                	ld	s4,48(sp)
    80005214:	7aa2                	ld	s5,40(sp)
    80005216:	6125                	addi	sp,sp,96
    80005218:	8082                	ret
      wakeup(&pi->nread);
    8000521a:	8562                	mv	a0,s8
    8000521c:	ffffd097          	auipc	ra,0xffffd
    80005220:	13c080e7          	jalr	316(ra) # 80002358 <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80005224:	85a6                	mv	a1,s1
    80005226:	855e                	mv	a0,s7
    80005228:	ffffd097          	auipc	ra,0xffffd
    8000522c:	0cc080e7          	jalr	204(ra) # 800022f4 <sleep>
  while(i < n){
    80005230:	05495f63          	bge	s2,s4,8000528e <pipewrite+0xde>
    if(pi->readopen == 0 || killed(pr)){
    80005234:	2204a783          	lw	a5,544(s1)
    80005238:	dfd5                	beqz	a5,800051f4 <pipewrite+0x44>
    8000523a:	854e                	mv	a0,s3
    8000523c:	ffffd097          	auipc	ra,0xffffd
    80005240:	3a6080e7          	jalr	934(ra) # 800025e2 <killed>
    80005244:	f945                	bnez	a0,800051f4 <pipewrite+0x44>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    80005246:	2184a783          	lw	a5,536(s1)
    8000524a:	21c4a703          	lw	a4,540(s1)
    8000524e:	2007879b          	addiw	a5,a5,512
    80005252:	fcf704e3          	beq	a4,a5,8000521a <pipewrite+0x6a>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80005256:	4685                	li	a3,1
    80005258:	01590633          	add	a2,s2,s5
    8000525c:	faf40593          	addi	a1,s0,-81
    80005260:	0509b503          	ld	a0,80(s3)
    80005264:	ffffc097          	auipc	ra,0xffffc
    80005268:	50a080e7          	jalr	1290(ra) # 8000176e <copyin>
    8000526c:	05650263          	beq	a0,s6,800052b0 <pipewrite+0x100>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80005270:	21c4a783          	lw	a5,540(s1)
    80005274:	0017871b          	addiw	a4,a5,1
    80005278:	20e4ae23          	sw	a4,540(s1)
    8000527c:	1ff7f793          	andi	a5,a5,511
    80005280:	97a6                	add	a5,a5,s1
    80005282:	faf44703          	lbu	a4,-81(s0)
    80005286:	00e78c23          	sb	a4,24(a5)
      i++;
    8000528a:	2905                	addiw	s2,s2,1
    8000528c:	b755                	j	80005230 <pipewrite+0x80>
    8000528e:	7b02                	ld	s6,32(sp)
    80005290:	6be2                	ld	s7,24(sp)
    80005292:	6c42                	ld	s8,16(sp)
  wakeup(&pi->nread);
    80005294:	21848513          	addi	a0,s1,536
    80005298:	ffffd097          	auipc	ra,0xffffd
    8000529c:	0c0080e7          	jalr	192(ra) # 80002358 <wakeup>
  release(&pi->lock);
    800052a0:	8526                	mv	a0,s1
    800052a2:	ffffc097          	auipc	ra,0xffffc
    800052a6:	a4a080e7          	jalr	-1462(ra) # 80000cec <release>
  return i;
    800052aa:	bfb1                	j	80005206 <pipewrite+0x56>
  int i = 0;
    800052ac:	4901                	li	s2,0
    800052ae:	b7dd                	j	80005294 <pipewrite+0xe4>
    800052b0:	7b02                	ld	s6,32(sp)
    800052b2:	6be2                	ld	s7,24(sp)
    800052b4:	6c42                	ld	s8,16(sp)
    800052b6:	bff9                	j	80005294 <pipewrite+0xe4>

00000000800052b8 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    800052b8:	715d                	addi	sp,sp,-80
    800052ba:	e486                	sd	ra,72(sp)
    800052bc:	e0a2                	sd	s0,64(sp)
    800052be:	fc26                	sd	s1,56(sp)
    800052c0:	f84a                	sd	s2,48(sp)
    800052c2:	f44e                	sd	s3,40(sp)
    800052c4:	f052                	sd	s4,32(sp)
    800052c6:	ec56                	sd	s5,24(sp)
    800052c8:	0880                	addi	s0,sp,80
    800052ca:	84aa                	mv	s1,a0
    800052cc:	892e                	mv	s2,a1
    800052ce:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    800052d0:	ffffc097          	auipc	ra,0xffffc
    800052d4:	7a6080e7          	jalr	1958(ra) # 80001a76 <myproc>
    800052d8:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    800052da:	8526                	mv	a0,s1
    800052dc:	ffffc097          	auipc	ra,0xffffc
    800052e0:	95c080e7          	jalr	-1700(ra) # 80000c38 <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    800052e4:	2184a703          	lw	a4,536(s1)
    800052e8:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    800052ec:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    800052f0:	02f71963          	bne	a4,a5,80005322 <piperead+0x6a>
    800052f4:	2244a783          	lw	a5,548(s1)
    800052f8:	cf95                	beqz	a5,80005334 <piperead+0x7c>
    if(killed(pr)){
    800052fa:	8552                	mv	a0,s4
    800052fc:	ffffd097          	auipc	ra,0xffffd
    80005300:	2e6080e7          	jalr	742(ra) # 800025e2 <killed>
    80005304:	e10d                	bnez	a0,80005326 <piperead+0x6e>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80005306:	85a6                	mv	a1,s1
    80005308:	854e                	mv	a0,s3
    8000530a:	ffffd097          	auipc	ra,0xffffd
    8000530e:	fea080e7          	jalr	-22(ra) # 800022f4 <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80005312:	2184a703          	lw	a4,536(s1)
    80005316:	21c4a783          	lw	a5,540(s1)
    8000531a:	fcf70de3          	beq	a4,a5,800052f4 <piperead+0x3c>
    8000531e:	e85a                	sd	s6,16(sp)
    80005320:	a819                	j	80005336 <piperead+0x7e>
    80005322:	e85a                	sd	s6,16(sp)
    80005324:	a809                	j	80005336 <piperead+0x7e>
      release(&pi->lock);
    80005326:	8526                	mv	a0,s1
    80005328:	ffffc097          	auipc	ra,0xffffc
    8000532c:	9c4080e7          	jalr	-1596(ra) # 80000cec <release>
      return -1;
    80005330:	59fd                	li	s3,-1
    80005332:	a0a5                	j	8000539a <piperead+0xe2>
    80005334:	e85a                	sd	s6,16(sp)
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80005336:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80005338:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    8000533a:	05505463          	blez	s5,80005382 <piperead+0xca>
    if(pi->nread == pi->nwrite)
    8000533e:	2184a783          	lw	a5,536(s1)
    80005342:	21c4a703          	lw	a4,540(s1)
    80005346:	02f70e63          	beq	a4,a5,80005382 <piperead+0xca>
    ch = pi->data[pi->nread++ % PIPESIZE];
    8000534a:	0017871b          	addiw	a4,a5,1
    8000534e:	20e4ac23          	sw	a4,536(s1)
    80005352:	1ff7f793          	andi	a5,a5,511
    80005356:	97a6                	add	a5,a5,s1
    80005358:	0187c783          	lbu	a5,24(a5)
    8000535c:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80005360:	4685                	li	a3,1
    80005362:	fbf40613          	addi	a2,s0,-65
    80005366:	85ca                	mv	a1,s2
    80005368:	050a3503          	ld	a0,80(s4)
    8000536c:	ffffc097          	auipc	ra,0xffffc
    80005370:	376080e7          	jalr	886(ra) # 800016e2 <copyout>
    80005374:	01650763          	beq	a0,s6,80005382 <piperead+0xca>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80005378:	2985                	addiw	s3,s3,1
    8000537a:	0905                	addi	s2,s2,1
    8000537c:	fd3a91e3          	bne	s5,s3,8000533e <piperead+0x86>
    80005380:	89d6                	mv	s3,s5
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    80005382:	21c48513          	addi	a0,s1,540
    80005386:	ffffd097          	auipc	ra,0xffffd
    8000538a:	fd2080e7          	jalr	-46(ra) # 80002358 <wakeup>
  release(&pi->lock);
    8000538e:	8526                	mv	a0,s1
    80005390:	ffffc097          	auipc	ra,0xffffc
    80005394:	95c080e7          	jalr	-1700(ra) # 80000cec <release>
    80005398:	6b42                	ld	s6,16(sp)
  return i;
}
    8000539a:	854e                	mv	a0,s3
    8000539c:	60a6                	ld	ra,72(sp)
    8000539e:	6406                	ld	s0,64(sp)
    800053a0:	74e2                	ld	s1,56(sp)
    800053a2:	7942                	ld	s2,48(sp)
    800053a4:	79a2                	ld	s3,40(sp)
    800053a6:	7a02                	ld	s4,32(sp)
    800053a8:	6ae2                	ld	s5,24(sp)
    800053aa:	6161                	addi	sp,sp,80
    800053ac:	8082                	ret

00000000800053ae <flags2perm>:
#include "elf.h"

static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

int flags2perm(int flags)
{
    800053ae:	1141                	addi	sp,sp,-16
    800053b0:	e422                	sd	s0,8(sp)
    800053b2:	0800                	addi	s0,sp,16
    800053b4:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    800053b6:	8905                	andi	a0,a0,1
    800053b8:	050e                	slli	a0,a0,0x3
      perm = PTE_X;
    if(flags & 0x2)
    800053ba:	8b89                	andi	a5,a5,2
    800053bc:	c399                	beqz	a5,800053c2 <flags2perm+0x14>
      perm |= PTE_W;
    800053be:	00456513          	ori	a0,a0,4
    return perm;
}
    800053c2:	6422                	ld	s0,8(sp)
    800053c4:	0141                	addi	sp,sp,16
    800053c6:	8082                	ret

00000000800053c8 <exec>:

int
exec(char *path, char **argv)
{
    800053c8:	df010113          	addi	sp,sp,-528
    800053cc:	20113423          	sd	ra,520(sp)
    800053d0:	20813023          	sd	s0,512(sp)
    800053d4:	ffa6                	sd	s1,504(sp)
    800053d6:	fbca                	sd	s2,496(sp)
    800053d8:	0c00                	addi	s0,sp,528
    800053da:	892a                	mv	s2,a0
    800053dc:	dea43c23          	sd	a0,-520(s0)
    800053e0:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    800053e4:	ffffc097          	auipc	ra,0xffffc
    800053e8:	692080e7          	jalr	1682(ra) # 80001a76 <myproc>
    800053ec:	84aa                	mv	s1,a0

  begin_op();
    800053ee:	fffff097          	auipc	ra,0xfffff
    800053f2:	43a080e7          	jalr	1082(ra) # 80004828 <begin_op>

  if((ip = namei(path)) == 0){
    800053f6:	854a                	mv	a0,s2
    800053f8:	fffff097          	auipc	ra,0xfffff
    800053fc:	230080e7          	jalr	560(ra) # 80004628 <namei>
    80005400:	c135                	beqz	a0,80005464 <exec+0x9c>
    80005402:	f3d2                	sd	s4,480(sp)
    80005404:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80005406:	fffff097          	auipc	ra,0xfffff
    8000540a:	a54080e7          	jalr	-1452(ra) # 80003e5a <ilock>

  // Check ELF header
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    8000540e:	04000713          	li	a4,64
    80005412:	4681                	li	a3,0
    80005414:	e5040613          	addi	a2,s0,-432
    80005418:	4581                	li	a1,0
    8000541a:	8552                	mv	a0,s4
    8000541c:	fffff097          	auipc	ra,0xfffff
    80005420:	cf6080e7          	jalr	-778(ra) # 80004112 <readi>
    80005424:	04000793          	li	a5,64
    80005428:	00f51a63          	bne	a0,a5,8000543c <exec+0x74>
    goto bad;

  if(elf.magic != ELF_MAGIC)
    8000542c:	e5042703          	lw	a4,-432(s0)
    80005430:	464c47b7          	lui	a5,0x464c4
    80005434:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80005438:	02f70c63          	beq	a4,a5,80005470 <exec+0xa8>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    8000543c:	8552                	mv	a0,s4
    8000543e:	fffff097          	auipc	ra,0xfffff
    80005442:	c82080e7          	jalr	-894(ra) # 800040c0 <iunlockput>
    end_op();
    80005446:	fffff097          	auipc	ra,0xfffff
    8000544a:	45c080e7          	jalr	1116(ra) # 800048a2 <end_op>
  }
  return -1;
    8000544e:	557d                	li	a0,-1
    80005450:	7a1e                	ld	s4,480(sp)
}
    80005452:	20813083          	ld	ra,520(sp)
    80005456:	20013403          	ld	s0,512(sp)
    8000545a:	74fe                	ld	s1,504(sp)
    8000545c:	795e                	ld	s2,496(sp)
    8000545e:	21010113          	addi	sp,sp,528
    80005462:	8082                	ret
    end_op();
    80005464:	fffff097          	auipc	ra,0xfffff
    80005468:	43e080e7          	jalr	1086(ra) # 800048a2 <end_op>
    return -1;
    8000546c:	557d                	li	a0,-1
    8000546e:	b7d5                	j	80005452 <exec+0x8a>
    80005470:	ebda                	sd	s6,464(sp)
  if((pagetable = proc_pagetable(p)) == 0)
    80005472:	8526                	mv	a0,s1
    80005474:	ffffc097          	auipc	ra,0xffffc
    80005478:	6c6080e7          	jalr	1734(ra) # 80001b3a <proc_pagetable>
    8000547c:	8b2a                	mv	s6,a0
    8000547e:	30050f63          	beqz	a0,8000579c <exec+0x3d4>
    80005482:	f7ce                	sd	s3,488(sp)
    80005484:	efd6                	sd	s5,472(sp)
    80005486:	e7de                	sd	s7,456(sp)
    80005488:	e3e2                	sd	s8,448(sp)
    8000548a:	ff66                	sd	s9,440(sp)
    8000548c:	fb6a                	sd	s10,432(sp)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000548e:	e7042d03          	lw	s10,-400(s0)
    80005492:	e8845783          	lhu	a5,-376(s0)
    80005496:	14078d63          	beqz	a5,800055f0 <exec+0x228>
    8000549a:	f76e                	sd	s11,424(sp)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    8000549c:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000549e:	4d81                	li	s11,0
    if(ph.vaddr % PGSIZE != 0)
    800054a0:	6c85                	lui	s9,0x1
    800054a2:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    800054a6:	def43823          	sd	a5,-528(s0)

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
    800054aa:	6a85                	lui	s5,0x1
    800054ac:	a0b5                	j	80005518 <exec+0x150>
      panic("loadseg: address should exist");
    800054ae:	00003517          	auipc	a0,0x3
    800054b2:	21250513          	addi	a0,a0,530 # 800086c0 <etext+0x6c0>
    800054b6:	ffffb097          	auipc	ra,0xffffb
    800054ba:	0aa080e7          	jalr	170(ra) # 80000560 <panic>
    if(sz - i < PGSIZE)
    800054be:	2481                	sext.w	s1,s1
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    800054c0:	8726                	mv	a4,s1
    800054c2:	012c06bb          	addw	a3,s8,s2
    800054c6:	4581                	li	a1,0
    800054c8:	8552                	mv	a0,s4
    800054ca:	fffff097          	auipc	ra,0xfffff
    800054ce:	c48080e7          	jalr	-952(ra) # 80004112 <readi>
    800054d2:	2501                	sext.w	a0,a0
    800054d4:	28a49863          	bne	s1,a0,80005764 <exec+0x39c>
  for(i = 0; i < sz; i += PGSIZE){
    800054d8:	012a893b          	addw	s2,s5,s2
    800054dc:	03397563          	bgeu	s2,s3,80005506 <exec+0x13e>
    pa = walkaddr(pagetable, va + i);
    800054e0:	02091593          	slli	a1,s2,0x20
    800054e4:	9181                	srli	a1,a1,0x20
    800054e6:	95de                	add	a1,a1,s7
    800054e8:	855a                	mv	a0,s6
    800054ea:	ffffc097          	auipc	ra,0xffffc
    800054ee:	bcc080e7          	jalr	-1076(ra) # 800010b6 <walkaddr>
    800054f2:	862a                	mv	a2,a0
    if(pa == 0)
    800054f4:	dd4d                	beqz	a0,800054ae <exec+0xe6>
    if(sz - i < PGSIZE)
    800054f6:	412984bb          	subw	s1,s3,s2
    800054fa:	0004879b          	sext.w	a5,s1
    800054fe:	fcfcf0e3          	bgeu	s9,a5,800054be <exec+0xf6>
    80005502:	84d6                	mv	s1,s5
    80005504:	bf6d                	j	800054be <exec+0xf6>
    sz = sz1;
    80005506:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000550a:	2d85                	addiw	s11,s11,1
    8000550c:	038d0d1b          	addiw	s10,s10,56
    80005510:	e8845783          	lhu	a5,-376(s0)
    80005514:	08fdd663          	bge	s11,a5,800055a0 <exec+0x1d8>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80005518:	2d01                	sext.w	s10,s10
    8000551a:	03800713          	li	a4,56
    8000551e:	86ea                	mv	a3,s10
    80005520:	e1840613          	addi	a2,s0,-488
    80005524:	4581                	li	a1,0
    80005526:	8552                	mv	a0,s4
    80005528:	fffff097          	auipc	ra,0xfffff
    8000552c:	bea080e7          	jalr	-1046(ra) # 80004112 <readi>
    80005530:	03800793          	li	a5,56
    80005534:	20f51063          	bne	a0,a5,80005734 <exec+0x36c>
    if(ph.type != ELF_PROG_LOAD)
    80005538:	e1842783          	lw	a5,-488(s0)
    8000553c:	4705                	li	a4,1
    8000553e:	fce796e3          	bne	a5,a4,8000550a <exec+0x142>
    if(ph.memsz < ph.filesz)
    80005542:	e4043483          	ld	s1,-448(s0)
    80005546:	e3843783          	ld	a5,-456(s0)
    8000554a:	1ef4e963          	bltu	s1,a5,8000573c <exec+0x374>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    8000554e:	e2843783          	ld	a5,-472(s0)
    80005552:	94be                	add	s1,s1,a5
    80005554:	1ef4e863          	bltu	s1,a5,80005744 <exec+0x37c>
    if(ph.vaddr % PGSIZE != 0)
    80005558:	df043703          	ld	a4,-528(s0)
    8000555c:	8ff9                	and	a5,a5,a4
    8000555e:	1e079763          	bnez	a5,8000574c <exec+0x384>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    80005562:	e1c42503          	lw	a0,-484(s0)
    80005566:	00000097          	auipc	ra,0x0
    8000556a:	e48080e7          	jalr	-440(ra) # 800053ae <flags2perm>
    8000556e:	86aa                	mv	a3,a0
    80005570:	8626                	mv	a2,s1
    80005572:	85ca                	mv	a1,s2
    80005574:	855a                	mv	a0,s6
    80005576:	ffffc097          	auipc	ra,0xffffc
    8000557a:	f04080e7          	jalr	-252(ra) # 8000147a <uvmalloc>
    8000557e:	e0a43423          	sd	a0,-504(s0)
    80005582:	1c050963          	beqz	a0,80005754 <exec+0x38c>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80005586:	e2843b83          	ld	s7,-472(s0)
    8000558a:	e2042c03          	lw	s8,-480(s0)
    8000558e:	e3842983          	lw	s3,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80005592:	00098463          	beqz	s3,8000559a <exec+0x1d2>
    80005596:	4901                	li	s2,0
    80005598:	b7a1                	j	800054e0 <exec+0x118>
    sz = sz1;
    8000559a:	e0843903          	ld	s2,-504(s0)
    8000559e:	b7b5                	j	8000550a <exec+0x142>
    800055a0:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    800055a2:	8552                	mv	a0,s4
    800055a4:	fffff097          	auipc	ra,0xfffff
    800055a8:	b1c080e7          	jalr	-1252(ra) # 800040c0 <iunlockput>
  end_op();
    800055ac:	fffff097          	auipc	ra,0xfffff
    800055b0:	2f6080e7          	jalr	758(ra) # 800048a2 <end_op>
  p = myproc();
    800055b4:	ffffc097          	auipc	ra,0xffffc
    800055b8:	4c2080e7          	jalr	1218(ra) # 80001a76 <myproc>
    800055bc:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    800055be:	04853c83          	ld	s9,72(a0)
  sz = PGROUNDUP(sz);
    800055c2:	6985                	lui	s3,0x1
    800055c4:	19fd                	addi	s3,s3,-1 # fff <_entry-0x7ffff001>
    800055c6:	99ca                	add	s3,s3,s2
    800055c8:	77fd                	lui	a5,0xfffff
    800055ca:	00f9f9b3          	and	s3,s3,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + 2*PGSIZE, PTE_W)) == 0)
    800055ce:	4691                	li	a3,4
    800055d0:	6609                	lui	a2,0x2
    800055d2:	964e                	add	a2,a2,s3
    800055d4:	85ce                	mv	a1,s3
    800055d6:	855a                	mv	a0,s6
    800055d8:	ffffc097          	auipc	ra,0xffffc
    800055dc:	ea2080e7          	jalr	-350(ra) # 8000147a <uvmalloc>
    800055e0:	892a                	mv	s2,a0
    800055e2:	e0a43423          	sd	a0,-504(s0)
    800055e6:	e519                	bnez	a0,800055f4 <exec+0x22c>
  if(pagetable)
    800055e8:	e1343423          	sd	s3,-504(s0)
    800055ec:	4a01                	li	s4,0
    800055ee:	aaa5                	j	80005766 <exec+0x39e>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800055f0:	4901                	li	s2,0
    800055f2:	bf45                	j	800055a2 <exec+0x1da>
  uvmclear(pagetable, sz-2*PGSIZE);
    800055f4:	75f9                	lui	a1,0xffffe
    800055f6:	95aa                	add	a1,a1,a0
    800055f8:	855a                	mv	a0,s6
    800055fa:	ffffc097          	auipc	ra,0xffffc
    800055fe:	0b6080e7          	jalr	182(ra) # 800016b0 <uvmclear>
  stackbase = sp - PGSIZE;
    80005602:	7bfd                	lui	s7,0xfffff
    80005604:	9bca                	add	s7,s7,s2
  for(argc = 0; argv[argc]; argc++) {
    80005606:	e0043783          	ld	a5,-512(s0)
    8000560a:	6388                	ld	a0,0(a5)
    8000560c:	c52d                	beqz	a0,80005676 <exec+0x2ae>
    8000560e:	e9040993          	addi	s3,s0,-368
    80005612:	f9040c13          	addi	s8,s0,-112
    80005616:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    80005618:	ffffc097          	auipc	ra,0xffffc
    8000561c:	890080e7          	jalr	-1904(ra) # 80000ea8 <strlen>
    80005620:	0015079b          	addiw	a5,a0,1
    80005624:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80005628:	ff07f913          	andi	s2,a5,-16
    if(sp < stackbase)
    8000562c:	13796863          	bltu	s2,s7,8000575c <exec+0x394>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80005630:	e0043d03          	ld	s10,-512(s0)
    80005634:	000d3a03          	ld	s4,0(s10)
    80005638:	8552                	mv	a0,s4
    8000563a:	ffffc097          	auipc	ra,0xffffc
    8000563e:	86e080e7          	jalr	-1938(ra) # 80000ea8 <strlen>
    80005642:	0015069b          	addiw	a3,a0,1
    80005646:	8652                	mv	a2,s4
    80005648:	85ca                	mv	a1,s2
    8000564a:	855a                	mv	a0,s6
    8000564c:	ffffc097          	auipc	ra,0xffffc
    80005650:	096080e7          	jalr	150(ra) # 800016e2 <copyout>
    80005654:	10054663          	bltz	a0,80005760 <exec+0x398>
    ustack[argc] = sp;
    80005658:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    8000565c:	0485                	addi	s1,s1,1
    8000565e:	008d0793          	addi	a5,s10,8
    80005662:	e0f43023          	sd	a5,-512(s0)
    80005666:	008d3503          	ld	a0,8(s10)
    8000566a:	c909                	beqz	a0,8000567c <exec+0x2b4>
    if(argc >= MAXARG)
    8000566c:	09a1                	addi	s3,s3,8
    8000566e:	fb8995e3          	bne	s3,s8,80005618 <exec+0x250>
  ip = 0;
    80005672:	4a01                	li	s4,0
    80005674:	a8cd                	j	80005766 <exec+0x39e>
  sp = sz;
    80005676:	e0843903          	ld	s2,-504(s0)
  for(argc = 0; argv[argc]; argc++) {
    8000567a:	4481                	li	s1,0
  ustack[argc] = 0;
    8000567c:	00349793          	slli	a5,s1,0x3
    80005680:	f9078793          	addi	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ffd7400>
    80005684:	97a2                	add	a5,a5,s0
    80005686:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    8000568a:	00148693          	addi	a3,s1,1
    8000568e:	068e                	slli	a3,a3,0x3
    80005690:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80005694:	ff097913          	andi	s2,s2,-16
  sz = sz1;
    80005698:	e0843983          	ld	s3,-504(s0)
  if(sp < stackbase)
    8000569c:	f57966e3          	bltu	s2,s7,800055e8 <exec+0x220>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    800056a0:	e9040613          	addi	a2,s0,-368
    800056a4:	85ca                	mv	a1,s2
    800056a6:	855a                	mv	a0,s6
    800056a8:	ffffc097          	auipc	ra,0xffffc
    800056ac:	03a080e7          	jalr	58(ra) # 800016e2 <copyout>
    800056b0:	0e054863          	bltz	a0,800057a0 <exec+0x3d8>
  p->trapframe->a1 = sp;
    800056b4:	058ab783          	ld	a5,88(s5) # 1058 <_entry-0x7fffefa8>
    800056b8:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    800056bc:	df843783          	ld	a5,-520(s0)
    800056c0:	0007c703          	lbu	a4,0(a5)
    800056c4:	cf11                	beqz	a4,800056e0 <exec+0x318>
    800056c6:	0785                	addi	a5,a5,1
    if(*s == '/')
    800056c8:	02f00693          	li	a3,47
    800056cc:	a039                	j	800056da <exec+0x312>
      last = s+1;
    800056ce:	def43c23          	sd	a5,-520(s0)
  for(last=s=path; *s; s++)
    800056d2:	0785                	addi	a5,a5,1
    800056d4:	fff7c703          	lbu	a4,-1(a5)
    800056d8:	c701                	beqz	a4,800056e0 <exec+0x318>
    if(*s == '/')
    800056da:	fed71ce3          	bne	a4,a3,800056d2 <exec+0x30a>
    800056de:	bfc5                	j	800056ce <exec+0x306>
  safestrcpy(p->name, last, sizeof(p->name));
    800056e0:	4641                	li	a2,16
    800056e2:	df843583          	ld	a1,-520(s0)
    800056e6:	158a8513          	addi	a0,s5,344
    800056ea:	ffffb097          	auipc	ra,0xffffb
    800056ee:	78c080e7          	jalr	1932(ra) # 80000e76 <safestrcpy>
  oldpagetable = p->pagetable;
    800056f2:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    800056f6:	056ab823          	sd	s6,80(s5)
  p->sz = sz;
    800056fa:	e0843783          	ld	a5,-504(s0)
    800056fe:	04fab423          	sd	a5,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    80005702:	058ab783          	ld	a5,88(s5)
    80005706:	e6843703          	ld	a4,-408(s0)
    8000570a:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    8000570c:	058ab783          	ld	a5,88(s5)
    80005710:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80005714:	85e6                	mv	a1,s9
    80005716:	ffffc097          	auipc	ra,0xffffc
    8000571a:	4c0080e7          	jalr	1216(ra) # 80001bd6 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    8000571e:	0004851b          	sext.w	a0,s1
    80005722:	79be                	ld	s3,488(sp)
    80005724:	7a1e                	ld	s4,480(sp)
    80005726:	6afe                	ld	s5,472(sp)
    80005728:	6b5e                	ld	s6,464(sp)
    8000572a:	6bbe                	ld	s7,456(sp)
    8000572c:	6c1e                	ld	s8,448(sp)
    8000572e:	7cfa                	ld	s9,440(sp)
    80005730:	7d5a                	ld	s10,432(sp)
    80005732:	b305                	j	80005452 <exec+0x8a>
    80005734:	e1243423          	sd	s2,-504(s0)
    80005738:	7dba                	ld	s11,424(sp)
    8000573a:	a035                	j	80005766 <exec+0x39e>
    8000573c:	e1243423          	sd	s2,-504(s0)
    80005740:	7dba                	ld	s11,424(sp)
    80005742:	a015                	j	80005766 <exec+0x39e>
    80005744:	e1243423          	sd	s2,-504(s0)
    80005748:	7dba                	ld	s11,424(sp)
    8000574a:	a831                	j	80005766 <exec+0x39e>
    8000574c:	e1243423          	sd	s2,-504(s0)
    80005750:	7dba                	ld	s11,424(sp)
    80005752:	a811                	j	80005766 <exec+0x39e>
    80005754:	e1243423          	sd	s2,-504(s0)
    80005758:	7dba                	ld	s11,424(sp)
    8000575a:	a031                	j	80005766 <exec+0x39e>
  ip = 0;
    8000575c:	4a01                	li	s4,0
    8000575e:	a021                	j	80005766 <exec+0x39e>
    80005760:	4a01                	li	s4,0
  if(pagetable)
    80005762:	a011                	j	80005766 <exec+0x39e>
    80005764:	7dba                	ld	s11,424(sp)
    proc_freepagetable(pagetable, sz);
    80005766:	e0843583          	ld	a1,-504(s0)
    8000576a:	855a                	mv	a0,s6
    8000576c:	ffffc097          	auipc	ra,0xffffc
    80005770:	46a080e7          	jalr	1130(ra) # 80001bd6 <proc_freepagetable>
  return -1;
    80005774:	557d                	li	a0,-1
  if(ip){
    80005776:	000a1b63          	bnez	s4,8000578c <exec+0x3c4>
    8000577a:	79be                	ld	s3,488(sp)
    8000577c:	7a1e                	ld	s4,480(sp)
    8000577e:	6afe                	ld	s5,472(sp)
    80005780:	6b5e                	ld	s6,464(sp)
    80005782:	6bbe                	ld	s7,456(sp)
    80005784:	6c1e                	ld	s8,448(sp)
    80005786:	7cfa                	ld	s9,440(sp)
    80005788:	7d5a                	ld	s10,432(sp)
    8000578a:	b1e1                	j	80005452 <exec+0x8a>
    8000578c:	79be                	ld	s3,488(sp)
    8000578e:	6afe                	ld	s5,472(sp)
    80005790:	6b5e                	ld	s6,464(sp)
    80005792:	6bbe                	ld	s7,456(sp)
    80005794:	6c1e                	ld	s8,448(sp)
    80005796:	7cfa                	ld	s9,440(sp)
    80005798:	7d5a                	ld	s10,432(sp)
    8000579a:	b14d                	j	8000543c <exec+0x74>
    8000579c:	6b5e                	ld	s6,464(sp)
    8000579e:	b979                	j	8000543c <exec+0x74>
  sz = sz1;
    800057a0:	e0843983          	ld	s3,-504(s0)
    800057a4:	b591                	j	800055e8 <exec+0x220>

00000000800057a6 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    800057a6:	7179                	addi	sp,sp,-48
    800057a8:	f406                	sd	ra,40(sp)
    800057aa:	f022                	sd	s0,32(sp)
    800057ac:	ec26                	sd	s1,24(sp)
    800057ae:	e84a                	sd	s2,16(sp)
    800057b0:	1800                	addi	s0,sp,48
    800057b2:	892e                	mv	s2,a1
    800057b4:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    800057b6:	fdc40593          	addi	a1,s0,-36
    800057ba:	ffffe097          	auipc	ra,0xffffe
    800057be:	8c8080e7          	jalr	-1848(ra) # 80003082 <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    800057c2:	fdc42703          	lw	a4,-36(s0)
    800057c6:	47bd                	li	a5,15
    800057c8:	02e7eb63          	bltu	a5,a4,800057fe <argfd+0x58>
    800057cc:	ffffc097          	auipc	ra,0xffffc
    800057d0:	2aa080e7          	jalr	682(ra) # 80001a76 <myproc>
    800057d4:	fdc42703          	lw	a4,-36(s0)
    800057d8:	01a70793          	addi	a5,a4,26
    800057dc:	078e                	slli	a5,a5,0x3
    800057de:	953e                	add	a0,a0,a5
    800057e0:	611c                	ld	a5,0(a0)
    800057e2:	c385                	beqz	a5,80005802 <argfd+0x5c>
    return -1;
  if(pfd)
    800057e4:	00090463          	beqz	s2,800057ec <argfd+0x46>
    *pfd = fd;
    800057e8:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    800057ec:	4501                	li	a0,0
  if(pf)
    800057ee:	c091                	beqz	s1,800057f2 <argfd+0x4c>
    *pf = f;
    800057f0:	e09c                	sd	a5,0(s1)
}
    800057f2:	70a2                	ld	ra,40(sp)
    800057f4:	7402                	ld	s0,32(sp)
    800057f6:	64e2                	ld	s1,24(sp)
    800057f8:	6942                	ld	s2,16(sp)
    800057fa:	6145                	addi	sp,sp,48
    800057fc:	8082                	ret
    return -1;
    800057fe:	557d                	li	a0,-1
    80005800:	bfcd                	j	800057f2 <argfd+0x4c>
    80005802:	557d                	li	a0,-1
    80005804:	b7fd                	j	800057f2 <argfd+0x4c>

0000000080005806 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80005806:	1101                	addi	sp,sp,-32
    80005808:	ec06                	sd	ra,24(sp)
    8000580a:	e822                	sd	s0,16(sp)
    8000580c:	e426                	sd	s1,8(sp)
    8000580e:	1000                	addi	s0,sp,32
    80005810:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80005812:	ffffc097          	auipc	ra,0xffffc
    80005816:	264080e7          	jalr	612(ra) # 80001a76 <myproc>
    8000581a:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    8000581c:	0d050793          	addi	a5,a0,208
    80005820:	4501                	li	a0,0
    80005822:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80005824:	6398                	ld	a4,0(a5)
    80005826:	cb19                	beqz	a4,8000583c <fdalloc+0x36>
  for(fd = 0; fd < NOFILE; fd++){
    80005828:	2505                	addiw	a0,a0,1
    8000582a:	07a1                	addi	a5,a5,8
    8000582c:	fed51ce3          	bne	a0,a3,80005824 <fdalloc+0x1e>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80005830:	557d                	li	a0,-1
}
    80005832:	60e2                	ld	ra,24(sp)
    80005834:	6442                	ld	s0,16(sp)
    80005836:	64a2                	ld	s1,8(sp)
    80005838:	6105                	addi	sp,sp,32
    8000583a:	8082                	ret
      p->ofile[fd] = f;
    8000583c:	01a50793          	addi	a5,a0,26
    80005840:	078e                	slli	a5,a5,0x3
    80005842:	963e                	add	a2,a2,a5
    80005844:	e204                	sd	s1,0(a2)
      return fd;
    80005846:	b7f5                	j	80005832 <fdalloc+0x2c>

0000000080005848 <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    80005848:	715d                	addi	sp,sp,-80
    8000584a:	e486                	sd	ra,72(sp)
    8000584c:	e0a2                	sd	s0,64(sp)
    8000584e:	fc26                	sd	s1,56(sp)
    80005850:	f84a                	sd	s2,48(sp)
    80005852:	f44e                	sd	s3,40(sp)
    80005854:	ec56                	sd	s5,24(sp)
    80005856:	e85a                	sd	s6,16(sp)
    80005858:	0880                	addi	s0,sp,80
    8000585a:	8b2e                	mv	s6,a1
    8000585c:	89b2                	mv	s3,a2
    8000585e:	8936                	mv	s2,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80005860:	fb040593          	addi	a1,s0,-80
    80005864:	fffff097          	auipc	ra,0xfffff
    80005868:	de2080e7          	jalr	-542(ra) # 80004646 <nameiparent>
    8000586c:	84aa                	mv	s1,a0
    8000586e:	14050e63          	beqz	a0,800059ca <create+0x182>
    return 0;

  ilock(dp);
    80005872:	ffffe097          	auipc	ra,0xffffe
    80005876:	5e8080e7          	jalr	1512(ra) # 80003e5a <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    8000587a:	4601                	li	a2,0
    8000587c:	fb040593          	addi	a1,s0,-80
    80005880:	8526                	mv	a0,s1
    80005882:	fffff097          	auipc	ra,0xfffff
    80005886:	ae4080e7          	jalr	-1308(ra) # 80004366 <dirlookup>
    8000588a:	8aaa                	mv	s5,a0
    8000588c:	c539                	beqz	a0,800058da <create+0x92>
    iunlockput(dp);
    8000588e:	8526                	mv	a0,s1
    80005890:	fffff097          	auipc	ra,0xfffff
    80005894:	830080e7          	jalr	-2000(ra) # 800040c0 <iunlockput>
    ilock(ip);
    80005898:	8556                	mv	a0,s5
    8000589a:	ffffe097          	auipc	ra,0xffffe
    8000589e:	5c0080e7          	jalr	1472(ra) # 80003e5a <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    800058a2:	4789                	li	a5,2
    800058a4:	02fb1463          	bne	s6,a5,800058cc <create+0x84>
    800058a8:	044ad783          	lhu	a5,68(s5)
    800058ac:	37f9                	addiw	a5,a5,-2
    800058ae:	17c2                	slli	a5,a5,0x30
    800058b0:	93c1                	srli	a5,a5,0x30
    800058b2:	4705                	li	a4,1
    800058b4:	00f76c63          	bltu	a4,a5,800058cc <create+0x84>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    800058b8:	8556                	mv	a0,s5
    800058ba:	60a6                	ld	ra,72(sp)
    800058bc:	6406                	ld	s0,64(sp)
    800058be:	74e2                	ld	s1,56(sp)
    800058c0:	7942                	ld	s2,48(sp)
    800058c2:	79a2                	ld	s3,40(sp)
    800058c4:	6ae2                	ld	s5,24(sp)
    800058c6:	6b42                	ld	s6,16(sp)
    800058c8:	6161                	addi	sp,sp,80
    800058ca:	8082                	ret
    iunlockput(ip);
    800058cc:	8556                	mv	a0,s5
    800058ce:	ffffe097          	auipc	ra,0xffffe
    800058d2:	7f2080e7          	jalr	2034(ra) # 800040c0 <iunlockput>
    return 0;
    800058d6:	4a81                	li	s5,0
    800058d8:	b7c5                	j	800058b8 <create+0x70>
    800058da:	f052                	sd	s4,32(sp)
  if((ip = ialloc(dp->dev, type)) == 0){
    800058dc:	85da                	mv	a1,s6
    800058de:	4088                	lw	a0,0(s1)
    800058e0:	ffffe097          	auipc	ra,0xffffe
    800058e4:	3d6080e7          	jalr	982(ra) # 80003cb6 <ialloc>
    800058e8:	8a2a                	mv	s4,a0
    800058ea:	c531                	beqz	a0,80005936 <create+0xee>
  ilock(ip);
    800058ec:	ffffe097          	auipc	ra,0xffffe
    800058f0:	56e080e7          	jalr	1390(ra) # 80003e5a <ilock>
  ip->major = major;
    800058f4:	053a1323          	sh	s3,70(s4)
  ip->minor = minor;
    800058f8:	052a1423          	sh	s2,72(s4)
  ip->nlink = 1;
    800058fc:	4905                	li	s2,1
    800058fe:	052a1523          	sh	s2,74(s4)
  iupdate(ip);
    80005902:	8552                	mv	a0,s4
    80005904:	ffffe097          	auipc	ra,0xffffe
    80005908:	48a080e7          	jalr	1162(ra) # 80003d8e <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    8000590c:	032b0d63          	beq	s6,s2,80005946 <create+0xfe>
  if(dirlink(dp, name, ip->inum) < 0)
    80005910:	004a2603          	lw	a2,4(s4)
    80005914:	fb040593          	addi	a1,s0,-80
    80005918:	8526                	mv	a0,s1
    8000591a:	fffff097          	auipc	ra,0xfffff
    8000591e:	c5c080e7          	jalr	-932(ra) # 80004576 <dirlink>
    80005922:	08054163          	bltz	a0,800059a4 <create+0x15c>
  iunlockput(dp);
    80005926:	8526                	mv	a0,s1
    80005928:	ffffe097          	auipc	ra,0xffffe
    8000592c:	798080e7          	jalr	1944(ra) # 800040c0 <iunlockput>
  return ip;
    80005930:	8ad2                	mv	s5,s4
    80005932:	7a02                	ld	s4,32(sp)
    80005934:	b751                	j	800058b8 <create+0x70>
    iunlockput(dp);
    80005936:	8526                	mv	a0,s1
    80005938:	ffffe097          	auipc	ra,0xffffe
    8000593c:	788080e7          	jalr	1928(ra) # 800040c0 <iunlockput>
    return 0;
    80005940:	8ad2                	mv	s5,s4
    80005942:	7a02                	ld	s4,32(sp)
    80005944:	bf95                	j	800058b8 <create+0x70>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80005946:	004a2603          	lw	a2,4(s4)
    8000594a:	00003597          	auipc	a1,0x3
    8000594e:	d9658593          	addi	a1,a1,-618 # 800086e0 <etext+0x6e0>
    80005952:	8552                	mv	a0,s4
    80005954:	fffff097          	auipc	ra,0xfffff
    80005958:	c22080e7          	jalr	-990(ra) # 80004576 <dirlink>
    8000595c:	04054463          	bltz	a0,800059a4 <create+0x15c>
    80005960:	40d0                	lw	a2,4(s1)
    80005962:	00003597          	auipc	a1,0x3
    80005966:	d8658593          	addi	a1,a1,-634 # 800086e8 <etext+0x6e8>
    8000596a:	8552                	mv	a0,s4
    8000596c:	fffff097          	auipc	ra,0xfffff
    80005970:	c0a080e7          	jalr	-1014(ra) # 80004576 <dirlink>
    80005974:	02054863          	bltz	a0,800059a4 <create+0x15c>
  if(dirlink(dp, name, ip->inum) < 0)
    80005978:	004a2603          	lw	a2,4(s4)
    8000597c:	fb040593          	addi	a1,s0,-80
    80005980:	8526                	mv	a0,s1
    80005982:	fffff097          	auipc	ra,0xfffff
    80005986:	bf4080e7          	jalr	-1036(ra) # 80004576 <dirlink>
    8000598a:	00054d63          	bltz	a0,800059a4 <create+0x15c>
    dp->nlink++;  // for ".."
    8000598e:	04a4d783          	lhu	a5,74(s1)
    80005992:	2785                	addiw	a5,a5,1
    80005994:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005998:	8526                	mv	a0,s1
    8000599a:	ffffe097          	auipc	ra,0xffffe
    8000599e:	3f4080e7          	jalr	1012(ra) # 80003d8e <iupdate>
    800059a2:	b751                	j	80005926 <create+0xde>
  ip->nlink = 0;
    800059a4:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    800059a8:	8552                	mv	a0,s4
    800059aa:	ffffe097          	auipc	ra,0xffffe
    800059ae:	3e4080e7          	jalr	996(ra) # 80003d8e <iupdate>
  iunlockput(ip);
    800059b2:	8552                	mv	a0,s4
    800059b4:	ffffe097          	auipc	ra,0xffffe
    800059b8:	70c080e7          	jalr	1804(ra) # 800040c0 <iunlockput>
  iunlockput(dp);
    800059bc:	8526                	mv	a0,s1
    800059be:	ffffe097          	auipc	ra,0xffffe
    800059c2:	702080e7          	jalr	1794(ra) # 800040c0 <iunlockput>
  return 0;
    800059c6:	7a02                	ld	s4,32(sp)
    800059c8:	bdc5                	j	800058b8 <create+0x70>
    return 0;
    800059ca:	8aaa                	mv	s5,a0
    800059cc:	b5f5                	j	800058b8 <create+0x70>

00000000800059ce <sys_dup>:
{
    800059ce:	7179                	addi	sp,sp,-48
    800059d0:	f406                	sd	ra,40(sp)
    800059d2:	f022                	sd	s0,32(sp)
    800059d4:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    800059d6:	fd840613          	addi	a2,s0,-40
    800059da:	4581                	li	a1,0
    800059dc:	4501                	li	a0,0
    800059de:	00000097          	auipc	ra,0x0
    800059e2:	dc8080e7          	jalr	-568(ra) # 800057a6 <argfd>
    return -1;
    800059e6:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    800059e8:	02054763          	bltz	a0,80005a16 <sys_dup+0x48>
    800059ec:	ec26                	sd	s1,24(sp)
    800059ee:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    800059f0:	fd843903          	ld	s2,-40(s0)
    800059f4:	854a                	mv	a0,s2
    800059f6:	00000097          	auipc	ra,0x0
    800059fa:	e10080e7          	jalr	-496(ra) # 80005806 <fdalloc>
    800059fe:	84aa                	mv	s1,a0
    return -1;
    80005a00:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80005a02:	00054f63          	bltz	a0,80005a20 <sys_dup+0x52>
  filedup(f);
    80005a06:	854a                	mv	a0,s2
    80005a08:	fffff097          	auipc	ra,0xfffff
    80005a0c:	298080e7          	jalr	664(ra) # 80004ca0 <filedup>
  return fd;
    80005a10:	87a6                	mv	a5,s1
    80005a12:	64e2                	ld	s1,24(sp)
    80005a14:	6942                	ld	s2,16(sp)
}
    80005a16:	853e                	mv	a0,a5
    80005a18:	70a2                	ld	ra,40(sp)
    80005a1a:	7402                	ld	s0,32(sp)
    80005a1c:	6145                	addi	sp,sp,48
    80005a1e:	8082                	ret
    80005a20:	64e2                	ld	s1,24(sp)
    80005a22:	6942                	ld	s2,16(sp)
    80005a24:	bfcd                	j	80005a16 <sys_dup+0x48>

0000000080005a26 <sys_read>:
{
    80005a26:	7179                	addi	sp,sp,-48
    80005a28:	f406                	sd	ra,40(sp)
    80005a2a:	f022                	sd	s0,32(sp)
    80005a2c:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80005a2e:	fd840593          	addi	a1,s0,-40
    80005a32:	4505                	li	a0,1
    80005a34:	ffffd097          	auipc	ra,0xffffd
    80005a38:	66e080e7          	jalr	1646(ra) # 800030a2 <argaddr>
  argint(2, &n);
    80005a3c:	fe440593          	addi	a1,s0,-28
    80005a40:	4509                	li	a0,2
    80005a42:	ffffd097          	auipc	ra,0xffffd
    80005a46:	640080e7          	jalr	1600(ra) # 80003082 <argint>
  if(argfd(0, 0, &f) < 0)
    80005a4a:	fe840613          	addi	a2,s0,-24
    80005a4e:	4581                	li	a1,0
    80005a50:	4501                	li	a0,0
    80005a52:	00000097          	auipc	ra,0x0
    80005a56:	d54080e7          	jalr	-684(ra) # 800057a6 <argfd>
    80005a5a:	87aa                	mv	a5,a0
    return -1;
    80005a5c:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80005a5e:	0007cc63          	bltz	a5,80005a76 <sys_read+0x50>
  return fileread(f, p, n);
    80005a62:	fe442603          	lw	a2,-28(s0)
    80005a66:	fd843583          	ld	a1,-40(s0)
    80005a6a:	fe843503          	ld	a0,-24(s0)
    80005a6e:	fffff097          	auipc	ra,0xfffff
    80005a72:	3d8080e7          	jalr	984(ra) # 80004e46 <fileread>
}
    80005a76:	70a2                	ld	ra,40(sp)
    80005a78:	7402                	ld	s0,32(sp)
    80005a7a:	6145                	addi	sp,sp,48
    80005a7c:	8082                	ret

0000000080005a7e <sys_write>:
{
    80005a7e:	7179                	addi	sp,sp,-48
    80005a80:	f406                	sd	ra,40(sp)
    80005a82:	f022                	sd	s0,32(sp)
    80005a84:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80005a86:	fd840593          	addi	a1,s0,-40
    80005a8a:	4505                	li	a0,1
    80005a8c:	ffffd097          	auipc	ra,0xffffd
    80005a90:	616080e7          	jalr	1558(ra) # 800030a2 <argaddr>
  argint(2, &n);
    80005a94:	fe440593          	addi	a1,s0,-28
    80005a98:	4509                	li	a0,2
    80005a9a:	ffffd097          	auipc	ra,0xffffd
    80005a9e:	5e8080e7          	jalr	1512(ra) # 80003082 <argint>
  if(argfd(0, 0, &f) < 0)
    80005aa2:	fe840613          	addi	a2,s0,-24
    80005aa6:	4581                	li	a1,0
    80005aa8:	4501                	li	a0,0
    80005aaa:	00000097          	auipc	ra,0x0
    80005aae:	cfc080e7          	jalr	-772(ra) # 800057a6 <argfd>
    80005ab2:	87aa                	mv	a5,a0
    return -1;
    80005ab4:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80005ab6:	0007cc63          	bltz	a5,80005ace <sys_write+0x50>
  return filewrite(f, p, n);
    80005aba:	fe442603          	lw	a2,-28(s0)
    80005abe:	fd843583          	ld	a1,-40(s0)
    80005ac2:	fe843503          	ld	a0,-24(s0)
    80005ac6:	fffff097          	auipc	ra,0xfffff
    80005aca:	452080e7          	jalr	1106(ra) # 80004f18 <filewrite>
}
    80005ace:	70a2                	ld	ra,40(sp)
    80005ad0:	7402                	ld	s0,32(sp)
    80005ad2:	6145                	addi	sp,sp,48
    80005ad4:	8082                	ret

0000000080005ad6 <sys_close>:
{
    80005ad6:	1101                	addi	sp,sp,-32
    80005ad8:	ec06                	sd	ra,24(sp)
    80005ada:	e822                	sd	s0,16(sp)
    80005adc:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    80005ade:	fe040613          	addi	a2,s0,-32
    80005ae2:	fec40593          	addi	a1,s0,-20
    80005ae6:	4501                	li	a0,0
    80005ae8:	00000097          	auipc	ra,0x0
    80005aec:	cbe080e7          	jalr	-834(ra) # 800057a6 <argfd>
    return -1;
    80005af0:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80005af2:	02054463          	bltz	a0,80005b1a <sys_close+0x44>
  myproc()->ofile[fd] = 0;
    80005af6:	ffffc097          	auipc	ra,0xffffc
    80005afa:	f80080e7          	jalr	-128(ra) # 80001a76 <myproc>
    80005afe:	fec42783          	lw	a5,-20(s0)
    80005b02:	07e9                	addi	a5,a5,26
    80005b04:	078e                	slli	a5,a5,0x3
    80005b06:	953e                	add	a0,a0,a5
    80005b08:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80005b0c:	fe043503          	ld	a0,-32(s0)
    80005b10:	fffff097          	auipc	ra,0xfffff
    80005b14:	1e2080e7          	jalr	482(ra) # 80004cf2 <fileclose>
  return 0;
    80005b18:	4781                	li	a5,0
}
    80005b1a:	853e                	mv	a0,a5
    80005b1c:	60e2                	ld	ra,24(sp)
    80005b1e:	6442                	ld	s0,16(sp)
    80005b20:	6105                	addi	sp,sp,32
    80005b22:	8082                	ret

0000000080005b24 <sys_fstat>:
{
    80005b24:	1101                	addi	sp,sp,-32
    80005b26:	ec06                	sd	ra,24(sp)
    80005b28:	e822                	sd	s0,16(sp)
    80005b2a:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80005b2c:	fe040593          	addi	a1,s0,-32
    80005b30:	4505                	li	a0,1
    80005b32:	ffffd097          	auipc	ra,0xffffd
    80005b36:	570080e7          	jalr	1392(ra) # 800030a2 <argaddr>
  if(argfd(0, 0, &f) < 0)
    80005b3a:	fe840613          	addi	a2,s0,-24
    80005b3e:	4581                	li	a1,0
    80005b40:	4501                	li	a0,0
    80005b42:	00000097          	auipc	ra,0x0
    80005b46:	c64080e7          	jalr	-924(ra) # 800057a6 <argfd>
    80005b4a:	87aa                	mv	a5,a0
    return -1;
    80005b4c:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80005b4e:	0007ca63          	bltz	a5,80005b62 <sys_fstat+0x3e>
  return filestat(f, st);
    80005b52:	fe043583          	ld	a1,-32(s0)
    80005b56:	fe843503          	ld	a0,-24(s0)
    80005b5a:	fffff097          	auipc	ra,0xfffff
    80005b5e:	27a080e7          	jalr	634(ra) # 80004dd4 <filestat>
}
    80005b62:	60e2                	ld	ra,24(sp)
    80005b64:	6442                	ld	s0,16(sp)
    80005b66:	6105                	addi	sp,sp,32
    80005b68:	8082                	ret

0000000080005b6a <sys_link>:
{
    80005b6a:	7169                	addi	sp,sp,-304
    80005b6c:	f606                	sd	ra,296(sp)
    80005b6e:	f222                	sd	s0,288(sp)
    80005b70:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005b72:	08000613          	li	a2,128
    80005b76:	ed040593          	addi	a1,s0,-304
    80005b7a:	4501                	li	a0,0
    80005b7c:	ffffd097          	auipc	ra,0xffffd
    80005b80:	546080e7          	jalr	1350(ra) # 800030c2 <argstr>
    return -1;
    80005b84:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005b86:	12054663          	bltz	a0,80005cb2 <sys_link+0x148>
    80005b8a:	08000613          	li	a2,128
    80005b8e:	f5040593          	addi	a1,s0,-176
    80005b92:	4505                	li	a0,1
    80005b94:	ffffd097          	auipc	ra,0xffffd
    80005b98:	52e080e7          	jalr	1326(ra) # 800030c2 <argstr>
    return -1;
    80005b9c:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005b9e:	10054a63          	bltz	a0,80005cb2 <sys_link+0x148>
    80005ba2:	ee26                	sd	s1,280(sp)
  begin_op();
    80005ba4:	fffff097          	auipc	ra,0xfffff
    80005ba8:	c84080e7          	jalr	-892(ra) # 80004828 <begin_op>
  if((ip = namei(old)) == 0){
    80005bac:	ed040513          	addi	a0,s0,-304
    80005bb0:	fffff097          	auipc	ra,0xfffff
    80005bb4:	a78080e7          	jalr	-1416(ra) # 80004628 <namei>
    80005bb8:	84aa                	mv	s1,a0
    80005bba:	c949                	beqz	a0,80005c4c <sys_link+0xe2>
  ilock(ip);
    80005bbc:	ffffe097          	auipc	ra,0xffffe
    80005bc0:	29e080e7          	jalr	670(ra) # 80003e5a <ilock>
  if(ip->type == T_DIR){
    80005bc4:	04449703          	lh	a4,68(s1)
    80005bc8:	4785                	li	a5,1
    80005bca:	08f70863          	beq	a4,a5,80005c5a <sys_link+0xf0>
    80005bce:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80005bd0:	04a4d783          	lhu	a5,74(s1)
    80005bd4:	2785                	addiw	a5,a5,1
    80005bd6:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005bda:	8526                	mv	a0,s1
    80005bdc:	ffffe097          	auipc	ra,0xffffe
    80005be0:	1b2080e7          	jalr	434(ra) # 80003d8e <iupdate>
  iunlock(ip);
    80005be4:	8526                	mv	a0,s1
    80005be6:	ffffe097          	auipc	ra,0xffffe
    80005bea:	33a080e7          	jalr	826(ra) # 80003f20 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    80005bee:	fd040593          	addi	a1,s0,-48
    80005bf2:	f5040513          	addi	a0,s0,-176
    80005bf6:	fffff097          	auipc	ra,0xfffff
    80005bfa:	a50080e7          	jalr	-1456(ra) # 80004646 <nameiparent>
    80005bfe:	892a                	mv	s2,a0
    80005c00:	cd35                	beqz	a0,80005c7c <sys_link+0x112>
  ilock(dp);
    80005c02:	ffffe097          	auipc	ra,0xffffe
    80005c06:	258080e7          	jalr	600(ra) # 80003e5a <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    80005c0a:	00092703          	lw	a4,0(s2)
    80005c0e:	409c                	lw	a5,0(s1)
    80005c10:	06f71163          	bne	a4,a5,80005c72 <sys_link+0x108>
    80005c14:	40d0                	lw	a2,4(s1)
    80005c16:	fd040593          	addi	a1,s0,-48
    80005c1a:	854a                	mv	a0,s2
    80005c1c:	fffff097          	auipc	ra,0xfffff
    80005c20:	95a080e7          	jalr	-1702(ra) # 80004576 <dirlink>
    80005c24:	04054763          	bltz	a0,80005c72 <sys_link+0x108>
  iunlockput(dp);
    80005c28:	854a                	mv	a0,s2
    80005c2a:	ffffe097          	auipc	ra,0xffffe
    80005c2e:	496080e7          	jalr	1174(ra) # 800040c0 <iunlockput>
  iput(ip);
    80005c32:	8526                	mv	a0,s1
    80005c34:	ffffe097          	auipc	ra,0xffffe
    80005c38:	3e4080e7          	jalr	996(ra) # 80004018 <iput>
  end_op();
    80005c3c:	fffff097          	auipc	ra,0xfffff
    80005c40:	c66080e7          	jalr	-922(ra) # 800048a2 <end_op>
  return 0;
    80005c44:	4781                	li	a5,0
    80005c46:	64f2                	ld	s1,280(sp)
    80005c48:	6952                	ld	s2,272(sp)
    80005c4a:	a0a5                	j	80005cb2 <sys_link+0x148>
    end_op();
    80005c4c:	fffff097          	auipc	ra,0xfffff
    80005c50:	c56080e7          	jalr	-938(ra) # 800048a2 <end_op>
    return -1;
    80005c54:	57fd                	li	a5,-1
    80005c56:	64f2                	ld	s1,280(sp)
    80005c58:	a8a9                	j	80005cb2 <sys_link+0x148>
    iunlockput(ip);
    80005c5a:	8526                	mv	a0,s1
    80005c5c:	ffffe097          	auipc	ra,0xffffe
    80005c60:	464080e7          	jalr	1124(ra) # 800040c0 <iunlockput>
    end_op();
    80005c64:	fffff097          	auipc	ra,0xfffff
    80005c68:	c3e080e7          	jalr	-962(ra) # 800048a2 <end_op>
    return -1;
    80005c6c:	57fd                	li	a5,-1
    80005c6e:	64f2                	ld	s1,280(sp)
    80005c70:	a089                	j	80005cb2 <sys_link+0x148>
    iunlockput(dp);
    80005c72:	854a                	mv	a0,s2
    80005c74:	ffffe097          	auipc	ra,0xffffe
    80005c78:	44c080e7          	jalr	1100(ra) # 800040c0 <iunlockput>
  ilock(ip);
    80005c7c:	8526                	mv	a0,s1
    80005c7e:	ffffe097          	auipc	ra,0xffffe
    80005c82:	1dc080e7          	jalr	476(ra) # 80003e5a <ilock>
  ip->nlink--;
    80005c86:	04a4d783          	lhu	a5,74(s1)
    80005c8a:	37fd                	addiw	a5,a5,-1
    80005c8c:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005c90:	8526                	mv	a0,s1
    80005c92:	ffffe097          	auipc	ra,0xffffe
    80005c96:	0fc080e7          	jalr	252(ra) # 80003d8e <iupdate>
  iunlockput(ip);
    80005c9a:	8526                	mv	a0,s1
    80005c9c:	ffffe097          	auipc	ra,0xffffe
    80005ca0:	424080e7          	jalr	1060(ra) # 800040c0 <iunlockput>
  end_op();
    80005ca4:	fffff097          	auipc	ra,0xfffff
    80005ca8:	bfe080e7          	jalr	-1026(ra) # 800048a2 <end_op>
  return -1;
    80005cac:	57fd                	li	a5,-1
    80005cae:	64f2                	ld	s1,280(sp)
    80005cb0:	6952                	ld	s2,272(sp)
}
    80005cb2:	853e                	mv	a0,a5
    80005cb4:	70b2                	ld	ra,296(sp)
    80005cb6:	7412                	ld	s0,288(sp)
    80005cb8:	6155                	addi	sp,sp,304
    80005cba:	8082                	ret

0000000080005cbc <sys_unlink>:
{
    80005cbc:	7151                	addi	sp,sp,-240
    80005cbe:	f586                	sd	ra,232(sp)
    80005cc0:	f1a2                	sd	s0,224(sp)
    80005cc2:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80005cc4:	08000613          	li	a2,128
    80005cc8:	f3040593          	addi	a1,s0,-208
    80005ccc:	4501                	li	a0,0
    80005cce:	ffffd097          	auipc	ra,0xffffd
    80005cd2:	3f4080e7          	jalr	1012(ra) # 800030c2 <argstr>
    80005cd6:	1a054a63          	bltz	a0,80005e8a <sys_unlink+0x1ce>
    80005cda:	eda6                	sd	s1,216(sp)
  begin_op();
    80005cdc:	fffff097          	auipc	ra,0xfffff
    80005ce0:	b4c080e7          	jalr	-1204(ra) # 80004828 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    80005ce4:	fb040593          	addi	a1,s0,-80
    80005ce8:	f3040513          	addi	a0,s0,-208
    80005cec:	fffff097          	auipc	ra,0xfffff
    80005cf0:	95a080e7          	jalr	-1702(ra) # 80004646 <nameiparent>
    80005cf4:	84aa                	mv	s1,a0
    80005cf6:	cd71                	beqz	a0,80005dd2 <sys_unlink+0x116>
  ilock(dp);
    80005cf8:	ffffe097          	auipc	ra,0xffffe
    80005cfc:	162080e7          	jalr	354(ra) # 80003e5a <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80005d00:	00003597          	auipc	a1,0x3
    80005d04:	9e058593          	addi	a1,a1,-1568 # 800086e0 <etext+0x6e0>
    80005d08:	fb040513          	addi	a0,s0,-80
    80005d0c:	ffffe097          	auipc	ra,0xffffe
    80005d10:	640080e7          	jalr	1600(ra) # 8000434c <namecmp>
    80005d14:	14050c63          	beqz	a0,80005e6c <sys_unlink+0x1b0>
    80005d18:	00003597          	auipc	a1,0x3
    80005d1c:	9d058593          	addi	a1,a1,-1584 # 800086e8 <etext+0x6e8>
    80005d20:	fb040513          	addi	a0,s0,-80
    80005d24:	ffffe097          	auipc	ra,0xffffe
    80005d28:	628080e7          	jalr	1576(ra) # 8000434c <namecmp>
    80005d2c:	14050063          	beqz	a0,80005e6c <sys_unlink+0x1b0>
    80005d30:	e9ca                	sd	s2,208(sp)
  if((ip = dirlookup(dp, name, &off)) == 0)
    80005d32:	f2c40613          	addi	a2,s0,-212
    80005d36:	fb040593          	addi	a1,s0,-80
    80005d3a:	8526                	mv	a0,s1
    80005d3c:	ffffe097          	auipc	ra,0xffffe
    80005d40:	62a080e7          	jalr	1578(ra) # 80004366 <dirlookup>
    80005d44:	892a                	mv	s2,a0
    80005d46:	12050263          	beqz	a0,80005e6a <sys_unlink+0x1ae>
  ilock(ip);
    80005d4a:	ffffe097          	auipc	ra,0xffffe
    80005d4e:	110080e7          	jalr	272(ra) # 80003e5a <ilock>
  if(ip->nlink < 1)
    80005d52:	04a91783          	lh	a5,74(s2)
    80005d56:	08f05563          	blez	a5,80005de0 <sys_unlink+0x124>
  if(ip->type == T_DIR && !isdirempty(ip)){
    80005d5a:	04491703          	lh	a4,68(s2)
    80005d5e:	4785                	li	a5,1
    80005d60:	08f70963          	beq	a4,a5,80005df2 <sys_unlink+0x136>
  memset(&de, 0, sizeof(de));
    80005d64:	4641                	li	a2,16
    80005d66:	4581                	li	a1,0
    80005d68:	fc040513          	addi	a0,s0,-64
    80005d6c:	ffffb097          	auipc	ra,0xffffb
    80005d70:	fc8080e7          	jalr	-56(ra) # 80000d34 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005d74:	4741                	li	a4,16
    80005d76:	f2c42683          	lw	a3,-212(s0)
    80005d7a:	fc040613          	addi	a2,s0,-64
    80005d7e:	4581                	li	a1,0
    80005d80:	8526                	mv	a0,s1
    80005d82:	ffffe097          	auipc	ra,0xffffe
    80005d86:	4a0080e7          	jalr	1184(ra) # 80004222 <writei>
    80005d8a:	47c1                	li	a5,16
    80005d8c:	0af51b63          	bne	a0,a5,80005e42 <sys_unlink+0x186>
  if(ip->type == T_DIR){
    80005d90:	04491703          	lh	a4,68(s2)
    80005d94:	4785                	li	a5,1
    80005d96:	0af70f63          	beq	a4,a5,80005e54 <sys_unlink+0x198>
  iunlockput(dp);
    80005d9a:	8526                	mv	a0,s1
    80005d9c:	ffffe097          	auipc	ra,0xffffe
    80005da0:	324080e7          	jalr	804(ra) # 800040c0 <iunlockput>
  ip->nlink--;
    80005da4:	04a95783          	lhu	a5,74(s2)
    80005da8:	37fd                	addiw	a5,a5,-1
    80005daa:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80005dae:	854a                	mv	a0,s2
    80005db0:	ffffe097          	auipc	ra,0xffffe
    80005db4:	fde080e7          	jalr	-34(ra) # 80003d8e <iupdate>
  iunlockput(ip);
    80005db8:	854a                	mv	a0,s2
    80005dba:	ffffe097          	auipc	ra,0xffffe
    80005dbe:	306080e7          	jalr	774(ra) # 800040c0 <iunlockput>
  end_op();
    80005dc2:	fffff097          	auipc	ra,0xfffff
    80005dc6:	ae0080e7          	jalr	-1312(ra) # 800048a2 <end_op>
  return 0;
    80005dca:	4501                	li	a0,0
    80005dcc:	64ee                	ld	s1,216(sp)
    80005dce:	694e                	ld	s2,208(sp)
    80005dd0:	a84d                	j	80005e82 <sys_unlink+0x1c6>
    end_op();
    80005dd2:	fffff097          	auipc	ra,0xfffff
    80005dd6:	ad0080e7          	jalr	-1328(ra) # 800048a2 <end_op>
    return -1;
    80005dda:	557d                	li	a0,-1
    80005ddc:	64ee                	ld	s1,216(sp)
    80005dde:	a055                	j	80005e82 <sys_unlink+0x1c6>
    80005de0:	e5ce                	sd	s3,200(sp)
    panic("unlink: nlink < 1");
    80005de2:	00003517          	auipc	a0,0x3
    80005de6:	90e50513          	addi	a0,a0,-1778 # 800086f0 <etext+0x6f0>
    80005dea:	ffffa097          	auipc	ra,0xffffa
    80005dee:	776080e7          	jalr	1910(ra) # 80000560 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005df2:	04c92703          	lw	a4,76(s2)
    80005df6:	02000793          	li	a5,32
    80005dfa:	f6e7f5e3          	bgeu	a5,a4,80005d64 <sys_unlink+0xa8>
    80005dfe:	e5ce                	sd	s3,200(sp)
    80005e00:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005e04:	4741                	li	a4,16
    80005e06:	86ce                	mv	a3,s3
    80005e08:	f1840613          	addi	a2,s0,-232
    80005e0c:	4581                	li	a1,0
    80005e0e:	854a                	mv	a0,s2
    80005e10:	ffffe097          	auipc	ra,0xffffe
    80005e14:	302080e7          	jalr	770(ra) # 80004112 <readi>
    80005e18:	47c1                	li	a5,16
    80005e1a:	00f51c63          	bne	a0,a5,80005e32 <sys_unlink+0x176>
    if(de.inum != 0)
    80005e1e:	f1845783          	lhu	a5,-232(s0)
    80005e22:	e7b5                	bnez	a5,80005e8e <sys_unlink+0x1d2>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005e24:	29c1                	addiw	s3,s3,16
    80005e26:	04c92783          	lw	a5,76(s2)
    80005e2a:	fcf9ede3          	bltu	s3,a5,80005e04 <sys_unlink+0x148>
    80005e2e:	69ae                	ld	s3,200(sp)
    80005e30:	bf15                	j	80005d64 <sys_unlink+0xa8>
      panic("isdirempty: readi");
    80005e32:	00003517          	auipc	a0,0x3
    80005e36:	8d650513          	addi	a0,a0,-1834 # 80008708 <etext+0x708>
    80005e3a:	ffffa097          	auipc	ra,0xffffa
    80005e3e:	726080e7          	jalr	1830(ra) # 80000560 <panic>
    80005e42:	e5ce                	sd	s3,200(sp)
    panic("unlink: writei");
    80005e44:	00003517          	auipc	a0,0x3
    80005e48:	8dc50513          	addi	a0,a0,-1828 # 80008720 <etext+0x720>
    80005e4c:	ffffa097          	auipc	ra,0xffffa
    80005e50:	714080e7          	jalr	1812(ra) # 80000560 <panic>
    dp->nlink--;
    80005e54:	04a4d783          	lhu	a5,74(s1)
    80005e58:	37fd                	addiw	a5,a5,-1
    80005e5a:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005e5e:	8526                	mv	a0,s1
    80005e60:	ffffe097          	auipc	ra,0xffffe
    80005e64:	f2e080e7          	jalr	-210(ra) # 80003d8e <iupdate>
    80005e68:	bf0d                	j	80005d9a <sys_unlink+0xde>
    80005e6a:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    80005e6c:	8526                	mv	a0,s1
    80005e6e:	ffffe097          	auipc	ra,0xffffe
    80005e72:	252080e7          	jalr	594(ra) # 800040c0 <iunlockput>
  end_op();
    80005e76:	fffff097          	auipc	ra,0xfffff
    80005e7a:	a2c080e7          	jalr	-1492(ra) # 800048a2 <end_op>
  return -1;
    80005e7e:	557d                	li	a0,-1
    80005e80:	64ee                	ld	s1,216(sp)
}
    80005e82:	70ae                	ld	ra,232(sp)
    80005e84:	740e                	ld	s0,224(sp)
    80005e86:	616d                	addi	sp,sp,240
    80005e88:	8082                	ret
    return -1;
    80005e8a:	557d                	li	a0,-1
    80005e8c:	bfdd                	j	80005e82 <sys_unlink+0x1c6>
    iunlockput(ip);
    80005e8e:	854a                	mv	a0,s2
    80005e90:	ffffe097          	auipc	ra,0xffffe
    80005e94:	230080e7          	jalr	560(ra) # 800040c0 <iunlockput>
    goto bad;
    80005e98:	694e                	ld	s2,208(sp)
    80005e9a:	69ae                	ld	s3,200(sp)
    80005e9c:	bfc1                	j	80005e6c <sys_unlink+0x1b0>

0000000080005e9e <sys_open>:

uint64
sys_open(void)
{
    80005e9e:	7131                	addi	sp,sp,-192
    80005ea0:	fd06                	sd	ra,184(sp)
    80005ea2:	f922                	sd	s0,176(sp)
    80005ea4:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80005ea6:	f4c40593          	addi	a1,s0,-180
    80005eaa:	4505                	li	a0,1
    80005eac:	ffffd097          	auipc	ra,0xffffd
    80005eb0:	1d6080e7          	jalr	470(ra) # 80003082 <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    80005eb4:	08000613          	li	a2,128
    80005eb8:	f5040593          	addi	a1,s0,-176
    80005ebc:	4501                	li	a0,0
    80005ebe:	ffffd097          	auipc	ra,0xffffd
    80005ec2:	204080e7          	jalr	516(ra) # 800030c2 <argstr>
    80005ec6:	87aa                	mv	a5,a0
    return -1;
    80005ec8:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    80005eca:	0a07ce63          	bltz	a5,80005f86 <sys_open+0xe8>
    80005ece:	f526                	sd	s1,168(sp)

  begin_op();
    80005ed0:	fffff097          	auipc	ra,0xfffff
    80005ed4:	958080e7          	jalr	-1704(ra) # 80004828 <begin_op>

  if(omode & O_CREATE){
    80005ed8:	f4c42783          	lw	a5,-180(s0)
    80005edc:	2007f793          	andi	a5,a5,512
    80005ee0:	cfd5                	beqz	a5,80005f9c <sys_open+0xfe>
    ip = create(path, T_FILE, 0, 0);
    80005ee2:	4681                	li	a3,0
    80005ee4:	4601                	li	a2,0
    80005ee6:	4589                	li	a1,2
    80005ee8:	f5040513          	addi	a0,s0,-176
    80005eec:	00000097          	auipc	ra,0x0
    80005ef0:	95c080e7          	jalr	-1700(ra) # 80005848 <create>
    80005ef4:	84aa                	mv	s1,a0
    if(ip == 0){
    80005ef6:	cd41                	beqz	a0,80005f8e <sys_open+0xf0>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    80005ef8:	04449703          	lh	a4,68(s1)
    80005efc:	478d                	li	a5,3
    80005efe:	00f71763          	bne	a4,a5,80005f0c <sys_open+0x6e>
    80005f02:	0464d703          	lhu	a4,70(s1)
    80005f06:	47a5                	li	a5,9
    80005f08:	0ee7e163          	bltu	a5,a4,80005fea <sys_open+0x14c>
    80005f0c:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    80005f0e:	fffff097          	auipc	ra,0xfffff
    80005f12:	d28080e7          	jalr	-728(ra) # 80004c36 <filealloc>
    80005f16:	892a                	mv	s2,a0
    80005f18:	c97d                	beqz	a0,8000600e <sys_open+0x170>
    80005f1a:	ed4e                	sd	s3,152(sp)
    80005f1c:	00000097          	auipc	ra,0x0
    80005f20:	8ea080e7          	jalr	-1814(ra) # 80005806 <fdalloc>
    80005f24:	89aa                	mv	s3,a0
    80005f26:	0c054e63          	bltz	a0,80006002 <sys_open+0x164>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80005f2a:	04449703          	lh	a4,68(s1)
    80005f2e:	478d                	li	a5,3
    80005f30:	0ef70c63          	beq	a4,a5,80006028 <sys_open+0x18a>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80005f34:	4789                	li	a5,2
    80005f36:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005f3a:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005f3e:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80005f42:	f4c42783          	lw	a5,-180(s0)
    80005f46:	0017c713          	xori	a4,a5,1
    80005f4a:	8b05                	andi	a4,a4,1
    80005f4c:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005f50:	0037f713          	andi	a4,a5,3
    80005f54:	00e03733          	snez	a4,a4
    80005f58:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80005f5c:	4007f793          	andi	a5,a5,1024
    80005f60:	c791                	beqz	a5,80005f6c <sys_open+0xce>
    80005f62:	04449703          	lh	a4,68(s1)
    80005f66:	4789                	li	a5,2
    80005f68:	0cf70763          	beq	a4,a5,80006036 <sys_open+0x198>
    itrunc(ip);
  }

  iunlock(ip);
    80005f6c:	8526                	mv	a0,s1
    80005f6e:	ffffe097          	auipc	ra,0xffffe
    80005f72:	fb2080e7          	jalr	-78(ra) # 80003f20 <iunlock>
  end_op();
    80005f76:	fffff097          	auipc	ra,0xfffff
    80005f7a:	92c080e7          	jalr	-1748(ra) # 800048a2 <end_op>

  return fd;
    80005f7e:	854e                	mv	a0,s3
    80005f80:	74aa                	ld	s1,168(sp)
    80005f82:	790a                	ld	s2,160(sp)
    80005f84:	69ea                	ld	s3,152(sp)
}
    80005f86:	70ea                	ld	ra,184(sp)
    80005f88:	744a                	ld	s0,176(sp)
    80005f8a:	6129                	addi	sp,sp,192
    80005f8c:	8082                	ret
      end_op();
    80005f8e:	fffff097          	auipc	ra,0xfffff
    80005f92:	914080e7          	jalr	-1772(ra) # 800048a2 <end_op>
      return -1;
    80005f96:	557d                	li	a0,-1
    80005f98:	74aa                	ld	s1,168(sp)
    80005f9a:	b7f5                	j	80005f86 <sys_open+0xe8>
    if((ip = namei(path)) == 0){
    80005f9c:	f5040513          	addi	a0,s0,-176
    80005fa0:	ffffe097          	auipc	ra,0xffffe
    80005fa4:	688080e7          	jalr	1672(ra) # 80004628 <namei>
    80005fa8:	84aa                	mv	s1,a0
    80005faa:	c90d                	beqz	a0,80005fdc <sys_open+0x13e>
    ilock(ip);
    80005fac:	ffffe097          	auipc	ra,0xffffe
    80005fb0:	eae080e7          	jalr	-338(ra) # 80003e5a <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    80005fb4:	04449703          	lh	a4,68(s1)
    80005fb8:	4785                	li	a5,1
    80005fba:	f2f71fe3          	bne	a4,a5,80005ef8 <sys_open+0x5a>
    80005fbe:	f4c42783          	lw	a5,-180(s0)
    80005fc2:	d7a9                	beqz	a5,80005f0c <sys_open+0x6e>
      iunlockput(ip);
    80005fc4:	8526                	mv	a0,s1
    80005fc6:	ffffe097          	auipc	ra,0xffffe
    80005fca:	0fa080e7          	jalr	250(ra) # 800040c0 <iunlockput>
      end_op();
    80005fce:	fffff097          	auipc	ra,0xfffff
    80005fd2:	8d4080e7          	jalr	-1836(ra) # 800048a2 <end_op>
      return -1;
    80005fd6:	557d                	li	a0,-1
    80005fd8:	74aa                	ld	s1,168(sp)
    80005fda:	b775                	j	80005f86 <sys_open+0xe8>
      end_op();
    80005fdc:	fffff097          	auipc	ra,0xfffff
    80005fe0:	8c6080e7          	jalr	-1850(ra) # 800048a2 <end_op>
      return -1;
    80005fe4:	557d                	li	a0,-1
    80005fe6:	74aa                	ld	s1,168(sp)
    80005fe8:	bf79                	j	80005f86 <sys_open+0xe8>
    iunlockput(ip);
    80005fea:	8526                	mv	a0,s1
    80005fec:	ffffe097          	auipc	ra,0xffffe
    80005ff0:	0d4080e7          	jalr	212(ra) # 800040c0 <iunlockput>
    end_op();
    80005ff4:	fffff097          	auipc	ra,0xfffff
    80005ff8:	8ae080e7          	jalr	-1874(ra) # 800048a2 <end_op>
    return -1;
    80005ffc:	557d                	li	a0,-1
    80005ffe:	74aa                	ld	s1,168(sp)
    80006000:	b759                	j	80005f86 <sys_open+0xe8>
      fileclose(f);
    80006002:	854a                	mv	a0,s2
    80006004:	fffff097          	auipc	ra,0xfffff
    80006008:	cee080e7          	jalr	-786(ra) # 80004cf2 <fileclose>
    8000600c:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    8000600e:	8526                	mv	a0,s1
    80006010:	ffffe097          	auipc	ra,0xffffe
    80006014:	0b0080e7          	jalr	176(ra) # 800040c0 <iunlockput>
    end_op();
    80006018:	fffff097          	auipc	ra,0xfffff
    8000601c:	88a080e7          	jalr	-1910(ra) # 800048a2 <end_op>
    return -1;
    80006020:	557d                	li	a0,-1
    80006022:	74aa                	ld	s1,168(sp)
    80006024:	790a                	ld	s2,160(sp)
    80006026:	b785                	j	80005f86 <sys_open+0xe8>
    f->type = FD_DEVICE;
    80006028:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    8000602c:	04649783          	lh	a5,70(s1)
    80006030:	02f91223          	sh	a5,36(s2)
    80006034:	b729                	j	80005f3e <sys_open+0xa0>
    itrunc(ip);
    80006036:	8526                	mv	a0,s1
    80006038:	ffffe097          	auipc	ra,0xffffe
    8000603c:	f34080e7          	jalr	-204(ra) # 80003f6c <itrunc>
    80006040:	b735                	j	80005f6c <sys_open+0xce>

0000000080006042 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80006042:	7175                	addi	sp,sp,-144
    80006044:	e506                	sd	ra,136(sp)
    80006046:	e122                	sd	s0,128(sp)
    80006048:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000604a:	ffffe097          	auipc	ra,0xffffe
    8000604e:	7de080e7          	jalr	2014(ra) # 80004828 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    80006052:	08000613          	li	a2,128
    80006056:	f7040593          	addi	a1,s0,-144
    8000605a:	4501                	li	a0,0
    8000605c:	ffffd097          	auipc	ra,0xffffd
    80006060:	066080e7          	jalr	102(ra) # 800030c2 <argstr>
    80006064:	02054963          	bltz	a0,80006096 <sys_mkdir+0x54>
    80006068:	4681                	li	a3,0
    8000606a:	4601                	li	a2,0
    8000606c:	4585                	li	a1,1
    8000606e:	f7040513          	addi	a0,s0,-144
    80006072:	fffff097          	auipc	ra,0xfffff
    80006076:	7d6080e7          	jalr	2006(ra) # 80005848 <create>
    8000607a:	cd11                	beqz	a0,80006096 <sys_mkdir+0x54>
    end_op();
    return -1;
  }
  iunlockput(ip);
    8000607c:	ffffe097          	auipc	ra,0xffffe
    80006080:	044080e7          	jalr	68(ra) # 800040c0 <iunlockput>
  end_op();
    80006084:	fffff097          	auipc	ra,0xfffff
    80006088:	81e080e7          	jalr	-2018(ra) # 800048a2 <end_op>
  return 0;
    8000608c:	4501                	li	a0,0
}
    8000608e:	60aa                	ld	ra,136(sp)
    80006090:	640a                	ld	s0,128(sp)
    80006092:	6149                	addi	sp,sp,144
    80006094:	8082                	ret
    end_op();
    80006096:	fffff097          	auipc	ra,0xfffff
    8000609a:	80c080e7          	jalr	-2036(ra) # 800048a2 <end_op>
    return -1;
    8000609e:	557d                	li	a0,-1
    800060a0:	b7fd                	j	8000608e <sys_mkdir+0x4c>

00000000800060a2 <sys_mknod>:

uint64
sys_mknod(void)
{
    800060a2:	7135                	addi	sp,sp,-160
    800060a4:	ed06                	sd	ra,152(sp)
    800060a6:	e922                	sd	s0,144(sp)
    800060a8:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    800060aa:	ffffe097          	auipc	ra,0xffffe
    800060ae:	77e080e7          	jalr	1918(ra) # 80004828 <begin_op>
  argint(1, &major);
    800060b2:	f6c40593          	addi	a1,s0,-148
    800060b6:	4505                	li	a0,1
    800060b8:	ffffd097          	auipc	ra,0xffffd
    800060bc:	fca080e7          	jalr	-54(ra) # 80003082 <argint>
  argint(2, &minor);
    800060c0:	f6840593          	addi	a1,s0,-152
    800060c4:	4509                	li	a0,2
    800060c6:	ffffd097          	auipc	ra,0xffffd
    800060ca:	fbc080e7          	jalr	-68(ra) # 80003082 <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800060ce:	08000613          	li	a2,128
    800060d2:	f7040593          	addi	a1,s0,-144
    800060d6:	4501                	li	a0,0
    800060d8:	ffffd097          	auipc	ra,0xffffd
    800060dc:	fea080e7          	jalr	-22(ra) # 800030c2 <argstr>
    800060e0:	02054b63          	bltz	a0,80006116 <sys_mknod+0x74>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    800060e4:	f6841683          	lh	a3,-152(s0)
    800060e8:	f6c41603          	lh	a2,-148(s0)
    800060ec:	458d                	li	a1,3
    800060ee:	f7040513          	addi	a0,s0,-144
    800060f2:	fffff097          	auipc	ra,0xfffff
    800060f6:	756080e7          	jalr	1878(ra) # 80005848 <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800060fa:	cd11                	beqz	a0,80006116 <sys_mknod+0x74>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800060fc:	ffffe097          	auipc	ra,0xffffe
    80006100:	fc4080e7          	jalr	-60(ra) # 800040c0 <iunlockput>
  end_op();
    80006104:	ffffe097          	auipc	ra,0xffffe
    80006108:	79e080e7          	jalr	1950(ra) # 800048a2 <end_op>
  return 0;
    8000610c:	4501                	li	a0,0
}
    8000610e:	60ea                	ld	ra,152(sp)
    80006110:	644a                	ld	s0,144(sp)
    80006112:	610d                	addi	sp,sp,160
    80006114:	8082                	ret
    end_op();
    80006116:	ffffe097          	auipc	ra,0xffffe
    8000611a:	78c080e7          	jalr	1932(ra) # 800048a2 <end_op>
    return -1;
    8000611e:	557d                	li	a0,-1
    80006120:	b7fd                	j	8000610e <sys_mknod+0x6c>

0000000080006122 <sys_chdir>:

uint64
sys_chdir(void)
{
    80006122:	7135                	addi	sp,sp,-160
    80006124:	ed06                	sd	ra,152(sp)
    80006126:	e922                	sd	s0,144(sp)
    80006128:	e14a                	sd	s2,128(sp)
    8000612a:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    8000612c:	ffffc097          	auipc	ra,0xffffc
    80006130:	94a080e7          	jalr	-1718(ra) # 80001a76 <myproc>
    80006134:	892a                	mv	s2,a0
  
  begin_op();
    80006136:	ffffe097          	auipc	ra,0xffffe
    8000613a:	6f2080e7          	jalr	1778(ra) # 80004828 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    8000613e:	08000613          	li	a2,128
    80006142:	f6040593          	addi	a1,s0,-160
    80006146:	4501                	li	a0,0
    80006148:	ffffd097          	auipc	ra,0xffffd
    8000614c:	f7a080e7          	jalr	-134(ra) # 800030c2 <argstr>
    80006150:	04054d63          	bltz	a0,800061aa <sys_chdir+0x88>
    80006154:	e526                	sd	s1,136(sp)
    80006156:	f6040513          	addi	a0,s0,-160
    8000615a:	ffffe097          	auipc	ra,0xffffe
    8000615e:	4ce080e7          	jalr	1230(ra) # 80004628 <namei>
    80006162:	84aa                	mv	s1,a0
    80006164:	c131                	beqz	a0,800061a8 <sys_chdir+0x86>
    end_op();
    return -1;
  }
  ilock(ip);
    80006166:	ffffe097          	auipc	ra,0xffffe
    8000616a:	cf4080e7          	jalr	-780(ra) # 80003e5a <ilock>
  if(ip->type != T_DIR){
    8000616e:	04449703          	lh	a4,68(s1)
    80006172:	4785                	li	a5,1
    80006174:	04f71163          	bne	a4,a5,800061b6 <sys_chdir+0x94>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80006178:	8526                	mv	a0,s1
    8000617a:	ffffe097          	auipc	ra,0xffffe
    8000617e:	da6080e7          	jalr	-602(ra) # 80003f20 <iunlock>
  iput(p->cwd);
    80006182:	15093503          	ld	a0,336(s2)
    80006186:	ffffe097          	auipc	ra,0xffffe
    8000618a:	e92080e7          	jalr	-366(ra) # 80004018 <iput>
  end_op();
    8000618e:	ffffe097          	auipc	ra,0xffffe
    80006192:	714080e7          	jalr	1812(ra) # 800048a2 <end_op>
  p->cwd = ip;
    80006196:	14993823          	sd	s1,336(s2)
  return 0;
    8000619a:	4501                	li	a0,0
    8000619c:	64aa                	ld	s1,136(sp)
}
    8000619e:	60ea                	ld	ra,152(sp)
    800061a0:	644a                	ld	s0,144(sp)
    800061a2:	690a                	ld	s2,128(sp)
    800061a4:	610d                	addi	sp,sp,160
    800061a6:	8082                	ret
    800061a8:	64aa                	ld	s1,136(sp)
    end_op();
    800061aa:	ffffe097          	auipc	ra,0xffffe
    800061ae:	6f8080e7          	jalr	1784(ra) # 800048a2 <end_op>
    return -1;
    800061b2:	557d                	li	a0,-1
    800061b4:	b7ed                	j	8000619e <sys_chdir+0x7c>
    iunlockput(ip);
    800061b6:	8526                	mv	a0,s1
    800061b8:	ffffe097          	auipc	ra,0xffffe
    800061bc:	f08080e7          	jalr	-248(ra) # 800040c0 <iunlockput>
    end_op();
    800061c0:	ffffe097          	auipc	ra,0xffffe
    800061c4:	6e2080e7          	jalr	1762(ra) # 800048a2 <end_op>
    return -1;
    800061c8:	557d                	li	a0,-1
    800061ca:	64aa                	ld	s1,136(sp)
    800061cc:	bfc9                	j	8000619e <sys_chdir+0x7c>

00000000800061ce <sys_exec>:

uint64
sys_exec(void)
{
    800061ce:	7121                	addi	sp,sp,-448
    800061d0:	ff06                	sd	ra,440(sp)
    800061d2:	fb22                	sd	s0,432(sp)
    800061d4:	0380                	addi	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    800061d6:	e4840593          	addi	a1,s0,-440
    800061da:	4505                	li	a0,1
    800061dc:	ffffd097          	auipc	ra,0xffffd
    800061e0:	ec6080e7          	jalr	-314(ra) # 800030a2 <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    800061e4:	08000613          	li	a2,128
    800061e8:	f5040593          	addi	a1,s0,-176
    800061ec:	4501                	li	a0,0
    800061ee:	ffffd097          	auipc	ra,0xffffd
    800061f2:	ed4080e7          	jalr	-300(ra) # 800030c2 <argstr>
    800061f6:	87aa                	mv	a5,a0
    return -1;
    800061f8:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    800061fa:	0e07c263          	bltz	a5,800062de <sys_exec+0x110>
    800061fe:	f726                	sd	s1,424(sp)
    80006200:	f34a                	sd	s2,416(sp)
    80006202:	ef4e                	sd	s3,408(sp)
    80006204:	eb52                	sd	s4,400(sp)
  }
  memset(argv, 0, sizeof(argv));
    80006206:	10000613          	li	a2,256
    8000620a:	4581                	li	a1,0
    8000620c:	e5040513          	addi	a0,s0,-432
    80006210:	ffffb097          	auipc	ra,0xffffb
    80006214:	b24080e7          	jalr	-1244(ra) # 80000d34 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80006218:	e5040493          	addi	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    8000621c:	89a6                	mv	s3,s1
    8000621e:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    80006220:	02000a13          	li	s4,32
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80006224:	00391513          	slli	a0,s2,0x3
    80006228:	e4040593          	addi	a1,s0,-448
    8000622c:	e4843783          	ld	a5,-440(s0)
    80006230:	953e                	add	a0,a0,a5
    80006232:	ffffd097          	auipc	ra,0xffffd
    80006236:	db2080e7          	jalr	-590(ra) # 80002fe4 <fetchaddr>
    8000623a:	02054a63          	bltz	a0,8000626e <sys_exec+0xa0>
      goto bad;
    }
    if(uarg == 0){
    8000623e:	e4043783          	ld	a5,-448(s0)
    80006242:	c7b9                	beqz	a5,80006290 <sys_exec+0xc2>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    80006244:	ffffb097          	auipc	ra,0xffffb
    80006248:	904080e7          	jalr	-1788(ra) # 80000b48 <kalloc>
    8000624c:	85aa                	mv	a1,a0
    8000624e:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    80006252:	cd11                	beqz	a0,8000626e <sys_exec+0xa0>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    80006254:	6605                	lui	a2,0x1
    80006256:	e4043503          	ld	a0,-448(s0)
    8000625a:	ffffd097          	auipc	ra,0xffffd
    8000625e:	ddc080e7          	jalr	-548(ra) # 80003036 <fetchstr>
    80006262:	00054663          	bltz	a0,8000626e <sys_exec+0xa0>
    if(i >= NELEM(argv)){
    80006266:	0905                	addi	s2,s2,1
    80006268:	09a1                	addi	s3,s3,8
    8000626a:	fb491de3          	bne	s2,s4,80006224 <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000626e:	f5040913          	addi	s2,s0,-176
    80006272:	6088                	ld	a0,0(s1)
    80006274:	c125                	beqz	a0,800062d4 <sys_exec+0x106>
    kfree(argv[i]);
    80006276:	ffffa097          	auipc	ra,0xffffa
    8000627a:	7d4080e7          	jalr	2004(ra) # 80000a4a <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000627e:	04a1                	addi	s1,s1,8
    80006280:	ff2499e3          	bne	s1,s2,80006272 <sys_exec+0xa4>
  return -1;
    80006284:	557d                	li	a0,-1
    80006286:	74ba                	ld	s1,424(sp)
    80006288:	791a                	ld	s2,416(sp)
    8000628a:	69fa                	ld	s3,408(sp)
    8000628c:	6a5a                	ld	s4,400(sp)
    8000628e:	a881                	j	800062de <sys_exec+0x110>
      argv[i] = 0;
    80006290:	0009079b          	sext.w	a5,s2
    80006294:	078e                	slli	a5,a5,0x3
    80006296:	fd078793          	addi	a5,a5,-48
    8000629a:	97a2                	add	a5,a5,s0
    8000629c:	e807b023          	sd	zero,-384(a5)
  int ret = exec(path, argv);
    800062a0:	e5040593          	addi	a1,s0,-432
    800062a4:	f5040513          	addi	a0,s0,-176
    800062a8:	fffff097          	auipc	ra,0xfffff
    800062ac:	120080e7          	jalr	288(ra) # 800053c8 <exec>
    800062b0:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800062b2:	f5040993          	addi	s3,s0,-176
    800062b6:	6088                	ld	a0,0(s1)
    800062b8:	c901                	beqz	a0,800062c8 <sys_exec+0xfa>
    kfree(argv[i]);
    800062ba:	ffffa097          	auipc	ra,0xffffa
    800062be:	790080e7          	jalr	1936(ra) # 80000a4a <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800062c2:	04a1                	addi	s1,s1,8
    800062c4:	ff3499e3          	bne	s1,s3,800062b6 <sys_exec+0xe8>
  return ret;
    800062c8:	854a                	mv	a0,s2
    800062ca:	74ba                	ld	s1,424(sp)
    800062cc:	791a                	ld	s2,416(sp)
    800062ce:	69fa                	ld	s3,408(sp)
    800062d0:	6a5a                	ld	s4,400(sp)
    800062d2:	a031                	j	800062de <sys_exec+0x110>
  return -1;
    800062d4:	557d                	li	a0,-1
    800062d6:	74ba                	ld	s1,424(sp)
    800062d8:	791a                	ld	s2,416(sp)
    800062da:	69fa                	ld	s3,408(sp)
    800062dc:	6a5a                	ld	s4,400(sp)
}
    800062de:	70fa                	ld	ra,440(sp)
    800062e0:	745a                	ld	s0,432(sp)
    800062e2:	6139                	addi	sp,sp,448
    800062e4:	8082                	ret

00000000800062e6 <sys_pipe>:

uint64
sys_pipe(void)
{
    800062e6:	7139                	addi	sp,sp,-64
    800062e8:	fc06                	sd	ra,56(sp)
    800062ea:	f822                	sd	s0,48(sp)
    800062ec:	f426                	sd	s1,40(sp)
    800062ee:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    800062f0:	ffffb097          	auipc	ra,0xffffb
    800062f4:	786080e7          	jalr	1926(ra) # 80001a76 <myproc>
    800062f8:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    800062fa:	fd840593          	addi	a1,s0,-40
    800062fe:	4501                	li	a0,0
    80006300:	ffffd097          	auipc	ra,0xffffd
    80006304:	da2080e7          	jalr	-606(ra) # 800030a2 <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    80006308:	fc840593          	addi	a1,s0,-56
    8000630c:	fd040513          	addi	a0,s0,-48
    80006310:	fffff097          	auipc	ra,0xfffff
    80006314:	d50080e7          	jalr	-688(ra) # 80005060 <pipealloc>
    return -1;
    80006318:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    8000631a:	0c054463          	bltz	a0,800063e2 <sys_pipe+0xfc>
  fd0 = -1;
    8000631e:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    80006322:	fd043503          	ld	a0,-48(s0)
    80006326:	fffff097          	auipc	ra,0xfffff
    8000632a:	4e0080e7          	jalr	1248(ra) # 80005806 <fdalloc>
    8000632e:	fca42223          	sw	a0,-60(s0)
    80006332:	08054b63          	bltz	a0,800063c8 <sys_pipe+0xe2>
    80006336:	fc843503          	ld	a0,-56(s0)
    8000633a:	fffff097          	auipc	ra,0xfffff
    8000633e:	4cc080e7          	jalr	1228(ra) # 80005806 <fdalloc>
    80006342:	fca42023          	sw	a0,-64(s0)
    80006346:	06054863          	bltz	a0,800063b6 <sys_pipe+0xd0>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    8000634a:	4691                	li	a3,4
    8000634c:	fc440613          	addi	a2,s0,-60
    80006350:	fd843583          	ld	a1,-40(s0)
    80006354:	68a8                	ld	a0,80(s1)
    80006356:	ffffb097          	auipc	ra,0xffffb
    8000635a:	38c080e7          	jalr	908(ra) # 800016e2 <copyout>
    8000635e:	02054063          	bltz	a0,8000637e <sys_pipe+0x98>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    80006362:	4691                	li	a3,4
    80006364:	fc040613          	addi	a2,s0,-64
    80006368:	fd843583          	ld	a1,-40(s0)
    8000636c:	0591                	addi	a1,a1,4
    8000636e:	68a8                	ld	a0,80(s1)
    80006370:	ffffb097          	auipc	ra,0xffffb
    80006374:	372080e7          	jalr	882(ra) # 800016e2 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80006378:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    8000637a:	06055463          	bgez	a0,800063e2 <sys_pipe+0xfc>
    p->ofile[fd0] = 0;
    8000637e:	fc442783          	lw	a5,-60(s0)
    80006382:	07e9                	addi	a5,a5,26
    80006384:	078e                	slli	a5,a5,0x3
    80006386:	97a6                	add	a5,a5,s1
    80006388:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    8000638c:	fc042783          	lw	a5,-64(s0)
    80006390:	07e9                	addi	a5,a5,26
    80006392:	078e                	slli	a5,a5,0x3
    80006394:	94be                	add	s1,s1,a5
    80006396:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    8000639a:	fd043503          	ld	a0,-48(s0)
    8000639e:	fffff097          	auipc	ra,0xfffff
    800063a2:	954080e7          	jalr	-1708(ra) # 80004cf2 <fileclose>
    fileclose(wf);
    800063a6:	fc843503          	ld	a0,-56(s0)
    800063aa:	fffff097          	auipc	ra,0xfffff
    800063ae:	948080e7          	jalr	-1720(ra) # 80004cf2 <fileclose>
    return -1;
    800063b2:	57fd                	li	a5,-1
    800063b4:	a03d                	j	800063e2 <sys_pipe+0xfc>
    if(fd0 >= 0)
    800063b6:	fc442783          	lw	a5,-60(s0)
    800063ba:	0007c763          	bltz	a5,800063c8 <sys_pipe+0xe2>
      p->ofile[fd0] = 0;
    800063be:	07e9                	addi	a5,a5,26
    800063c0:	078e                	slli	a5,a5,0x3
    800063c2:	97a6                	add	a5,a5,s1
    800063c4:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    800063c8:	fd043503          	ld	a0,-48(s0)
    800063cc:	fffff097          	auipc	ra,0xfffff
    800063d0:	926080e7          	jalr	-1754(ra) # 80004cf2 <fileclose>
    fileclose(wf);
    800063d4:	fc843503          	ld	a0,-56(s0)
    800063d8:	fffff097          	auipc	ra,0xfffff
    800063dc:	91a080e7          	jalr	-1766(ra) # 80004cf2 <fileclose>
    return -1;
    800063e0:	57fd                	li	a5,-1
}
    800063e2:	853e                	mv	a0,a5
    800063e4:	70e2                	ld	ra,56(sp)
    800063e6:	7442                	ld	s0,48(sp)
    800063e8:	74a2                	ld	s1,40(sp)
    800063ea:	6121                	addi	sp,sp,64
    800063ec:	8082                	ret
	...

00000000800063f0 <kernelvec>:
    800063f0:	7111                	addi	sp,sp,-256
    800063f2:	e006                	sd	ra,0(sp)
    800063f4:	e40a                	sd	sp,8(sp)
    800063f6:	e80e                	sd	gp,16(sp)
    800063f8:	ec12                	sd	tp,24(sp)
    800063fa:	f016                	sd	t0,32(sp)
    800063fc:	f41a                	sd	t1,40(sp)
    800063fe:	f81e                	sd	t2,48(sp)
    80006400:	fc22                	sd	s0,56(sp)
    80006402:	e0a6                	sd	s1,64(sp)
    80006404:	e4aa                	sd	a0,72(sp)
    80006406:	e8ae                	sd	a1,80(sp)
    80006408:	ecb2                	sd	a2,88(sp)
    8000640a:	f0b6                	sd	a3,96(sp)
    8000640c:	f4ba                	sd	a4,104(sp)
    8000640e:	f8be                	sd	a5,112(sp)
    80006410:	fcc2                	sd	a6,120(sp)
    80006412:	e146                	sd	a7,128(sp)
    80006414:	e54a                	sd	s2,136(sp)
    80006416:	e94e                	sd	s3,144(sp)
    80006418:	ed52                	sd	s4,152(sp)
    8000641a:	f156                	sd	s5,160(sp)
    8000641c:	f55a                	sd	s6,168(sp)
    8000641e:	f95e                	sd	s7,176(sp)
    80006420:	fd62                	sd	s8,184(sp)
    80006422:	e1e6                	sd	s9,192(sp)
    80006424:	e5ea                	sd	s10,200(sp)
    80006426:	e9ee                	sd	s11,208(sp)
    80006428:	edf2                	sd	t3,216(sp)
    8000642a:	f1f6                	sd	t4,224(sp)
    8000642c:	f5fa                	sd	t5,232(sp)
    8000642e:	f9fe                	sd	t6,240(sp)
    80006430:	9effc0ef          	jal	80002e1e <kerneltrap>
    80006434:	6082                	ld	ra,0(sp)
    80006436:	6122                	ld	sp,8(sp)
    80006438:	61c2                	ld	gp,16(sp)
    8000643a:	7282                	ld	t0,32(sp)
    8000643c:	7322                	ld	t1,40(sp)
    8000643e:	73c2                	ld	t2,48(sp)
    80006440:	7462                	ld	s0,56(sp)
    80006442:	6486                	ld	s1,64(sp)
    80006444:	6526                	ld	a0,72(sp)
    80006446:	65c6                	ld	a1,80(sp)
    80006448:	6666                	ld	a2,88(sp)
    8000644a:	7686                	ld	a3,96(sp)
    8000644c:	7726                	ld	a4,104(sp)
    8000644e:	77c6                	ld	a5,112(sp)
    80006450:	7866                	ld	a6,120(sp)
    80006452:	688a                	ld	a7,128(sp)
    80006454:	692a                	ld	s2,136(sp)
    80006456:	69ca                	ld	s3,144(sp)
    80006458:	6a6a                	ld	s4,152(sp)
    8000645a:	7a8a                	ld	s5,160(sp)
    8000645c:	7b2a                	ld	s6,168(sp)
    8000645e:	7bca                	ld	s7,176(sp)
    80006460:	7c6a                	ld	s8,184(sp)
    80006462:	6c8e                	ld	s9,192(sp)
    80006464:	6d2e                	ld	s10,200(sp)
    80006466:	6dce                	ld	s11,208(sp)
    80006468:	6e6e                	ld	t3,216(sp)
    8000646a:	7e8e                	ld	t4,224(sp)
    8000646c:	7f2e                	ld	t5,232(sp)
    8000646e:	7fce                	ld	t6,240(sp)
    80006470:	6111                	addi	sp,sp,256
    80006472:	10200073          	sret
    80006476:	00000013          	nop
    8000647a:	00000013          	nop
    8000647e:	0001                	nop

0000000080006480 <timervec>:
    80006480:	34051573          	csrrw	a0,mscratch,a0
    80006484:	e10c                	sd	a1,0(a0)
    80006486:	e510                	sd	a2,8(a0)
    80006488:	e914                	sd	a3,16(a0)
    8000648a:	6d0c                	ld	a1,24(a0)
    8000648c:	7110                	ld	a2,32(a0)
    8000648e:	6194                	ld	a3,0(a1)
    80006490:	96b2                	add	a3,a3,a2
    80006492:	e194                	sd	a3,0(a1)
    80006494:	4589                	li	a1,2
    80006496:	14459073          	csrw	sip,a1
    8000649a:	6914                	ld	a3,16(a0)
    8000649c:	6510                	ld	a2,8(a0)
    8000649e:	610c                	ld	a1,0(a0)
    800064a0:	34051573          	csrrw	a0,mscratch,a0
    800064a4:	30200073          	mret
	...

00000000800064aa <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    800064aa:	1141                	addi	sp,sp,-16
    800064ac:	e422                	sd	s0,8(sp)
    800064ae:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    800064b0:	0c0007b7          	lui	a5,0xc000
    800064b4:	4705                	li	a4,1
    800064b6:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    800064b8:	0c0007b7          	lui	a5,0xc000
    800064bc:	c3d8                	sw	a4,4(a5)
}
    800064be:	6422                	ld	s0,8(sp)
    800064c0:	0141                	addi	sp,sp,16
    800064c2:	8082                	ret

00000000800064c4 <plicinithart>:

void
plicinithart(void)
{
    800064c4:	1141                	addi	sp,sp,-16
    800064c6:	e406                	sd	ra,8(sp)
    800064c8:	e022                	sd	s0,0(sp)
    800064ca:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800064cc:	ffffb097          	auipc	ra,0xffffb
    800064d0:	57e080e7          	jalr	1406(ra) # 80001a4a <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    800064d4:	0085171b          	slliw	a4,a0,0x8
    800064d8:	0c0027b7          	lui	a5,0xc002
    800064dc:	97ba                	add	a5,a5,a4
    800064de:	40200713          	li	a4,1026
    800064e2:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    800064e6:	00d5151b          	slliw	a0,a0,0xd
    800064ea:	0c2017b7          	lui	a5,0xc201
    800064ee:	97aa                	add	a5,a5,a0
    800064f0:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    800064f4:	60a2                	ld	ra,8(sp)
    800064f6:	6402                	ld	s0,0(sp)
    800064f8:	0141                	addi	sp,sp,16
    800064fa:	8082                	ret

00000000800064fc <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    800064fc:	1141                	addi	sp,sp,-16
    800064fe:	e406                	sd	ra,8(sp)
    80006500:	e022                	sd	s0,0(sp)
    80006502:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80006504:	ffffb097          	auipc	ra,0xffffb
    80006508:	546080e7          	jalr	1350(ra) # 80001a4a <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    8000650c:	00d5151b          	slliw	a0,a0,0xd
    80006510:	0c2017b7          	lui	a5,0xc201
    80006514:	97aa                	add	a5,a5,a0
  return irq;
}
    80006516:	43c8                	lw	a0,4(a5)
    80006518:	60a2                	ld	ra,8(sp)
    8000651a:	6402                	ld	s0,0(sp)
    8000651c:	0141                	addi	sp,sp,16
    8000651e:	8082                	ret

0000000080006520 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80006520:	1101                	addi	sp,sp,-32
    80006522:	ec06                	sd	ra,24(sp)
    80006524:	e822                	sd	s0,16(sp)
    80006526:	e426                	sd	s1,8(sp)
    80006528:	1000                	addi	s0,sp,32
    8000652a:	84aa                	mv	s1,a0
  int hart = cpuid();
    8000652c:	ffffb097          	auipc	ra,0xffffb
    80006530:	51e080e7          	jalr	1310(ra) # 80001a4a <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    80006534:	00d5151b          	slliw	a0,a0,0xd
    80006538:	0c2017b7          	lui	a5,0xc201
    8000653c:	97aa                	add	a5,a5,a0
    8000653e:	c3c4                	sw	s1,4(a5)
}
    80006540:	60e2                	ld	ra,24(sp)
    80006542:	6442                	ld	s0,16(sp)
    80006544:	64a2                	ld	s1,8(sp)
    80006546:	6105                	addi	sp,sp,32
    80006548:	8082                	ret

000000008000654a <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    8000654a:	1141                	addi	sp,sp,-16
    8000654c:	e406                	sd	ra,8(sp)
    8000654e:	e022                	sd	s0,0(sp)
    80006550:	0800                	addi	s0,sp,16
  if(i >= NUM)
    80006552:	479d                	li	a5,7
    80006554:	04a7cc63          	blt	a5,a0,800065ac <free_desc+0x62>
    panic("free_desc 1");
  if(disk.free[i])
    80006558:	00021797          	auipc	a5,0x21
    8000655c:	4f878793          	addi	a5,a5,1272 # 80027a50 <disk>
    80006560:	97aa                	add	a5,a5,a0
    80006562:	0187c783          	lbu	a5,24(a5)
    80006566:	ebb9                	bnez	a5,800065bc <free_desc+0x72>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80006568:	00451693          	slli	a3,a0,0x4
    8000656c:	00021797          	auipc	a5,0x21
    80006570:	4e478793          	addi	a5,a5,1252 # 80027a50 <disk>
    80006574:	6398                	ld	a4,0(a5)
    80006576:	9736                	add	a4,a4,a3
    80006578:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    8000657c:	6398                	ld	a4,0(a5)
    8000657e:	9736                	add	a4,a4,a3
    80006580:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80006584:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80006588:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    8000658c:	97aa                	add	a5,a5,a0
    8000658e:	4705                	li	a4,1
    80006590:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80006594:	00021517          	auipc	a0,0x21
    80006598:	4d450513          	addi	a0,a0,1236 # 80027a68 <disk+0x18>
    8000659c:	ffffc097          	auipc	ra,0xffffc
    800065a0:	dbc080e7          	jalr	-580(ra) # 80002358 <wakeup>
}
    800065a4:	60a2                	ld	ra,8(sp)
    800065a6:	6402                	ld	s0,0(sp)
    800065a8:	0141                	addi	sp,sp,16
    800065aa:	8082                	ret
    panic("free_desc 1");
    800065ac:	00002517          	auipc	a0,0x2
    800065b0:	18450513          	addi	a0,a0,388 # 80008730 <etext+0x730>
    800065b4:	ffffa097          	auipc	ra,0xffffa
    800065b8:	fac080e7          	jalr	-84(ra) # 80000560 <panic>
    panic("free_desc 2");
    800065bc:	00002517          	auipc	a0,0x2
    800065c0:	18450513          	addi	a0,a0,388 # 80008740 <etext+0x740>
    800065c4:	ffffa097          	auipc	ra,0xffffa
    800065c8:	f9c080e7          	jalr	-100(ra) # 80000560 <panic>

00000000800065cc <virtio_disk_init>:
{
    800065cc:	1101                	addi	sp,sp,-32
    800065ce:	ec06                	sd	ra,24(sp)
    800065d0:	e822                	sd	s0,16(sp)
    800065d2:	e426                	sd	s1,8(sp)
    800065d4:	e04a                	sd	s2,0(sp)
    800065d6:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    800065d8:	00002597          	auipc	a1,0x2
    800065dc:	17858593          	addi	a1,a1,376 # 80008750 <etext+0x750>
    800065e0:	00021517          	auipc	a0,0x21
    800065e4:	59850513          	addi	a0,a0,1432 # 80027b78 <disk+0x128>
    800065e8:	ffffa097          	auipc	ra,0xffffa
    800065ec:	5c0080e7          	jalr	1472(ra) # 80000ba8 <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800065f0:	100017b7          	lui	a5,0x10001
    800065f4:	4398                	lw	a4,0(a5)
    800065f6:	2701                	sext.w	a4,a4
    800065f8:	747277b7          	lui	a5,0x74727
    800065fc:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80006600:	18f71c63          	bne	a4,a5,80006798 <virtio_disk_init+0x1cc>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80006604:	100017b7          	lui	a5,0x10001
    80006608:	0791                	addi	a5,a5,4 # 10001004 <_entry-0x6fffeffc>
    8000660a:	439c                	lw	a5,0(a5)
    8000660c:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    8000660e:	4709                	li	a4,2
    80006610:	18e79463          	bne	a5,a4,80006798 <virtio_disk_init+0x1cc>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80006614:	100017b7          	lui	a5,0x10001
    80006618:	07a1                	addi	a5,a5,8 # 10001008 <_entry-0x6fffeff8>
    8000661a:	439c                	lw	a5,0(a5)
    8000661c:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    8000661e:	16e79d63          	bne	a5,a4,80006798 <virtio_disk_init+0x1cc>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    80006622:	100017b7          	lui	a5,0x10001
    80006626:	47d8                	lw	a4,12(a5)
    80006628:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000662a:	554d47b7          	lui	a5,0x554d4
    8000662e:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80006632:	16f71363          	bne	a4,a5,80006798 <virtio_disk_init+0x1cc>
  *R(VIRTIO_MMIO_STATUS) = status;
    80006636:	100017b7          	lui	a5,0x10001
    8000663a:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    8000663e:	4705                	li	a4,1
    80006640:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80006642:	470d                	li	a4,3
    80006644:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80006646:	10001737          	lui	a4,0x10001
    8000664a:	4b14                	lw	a3,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    8000664c:	c7ffe737          	lui	a4,0xc7ffe
    80006650:	75f70713          	addi	a4,a4,1887 # ffffffffc7ffe75f <end+0xffffffff47fd6bcf>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80006654:	8ef9                	and	a3,a3,a4
    80006656:	10001737          	lui	a4,0x10001
    8000665a:	d314                	sw	a3,32(a4)
  *R(VIRTIO_MMIO_STATUS) = status;
    8000665c:	472d                	li	a4,11
    8000665e:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80006660:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80006664:	439c                	lw	a5,0(a5)
    80006666:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    8000666a:	8ba1                	andi	a5,a5,8
    8000666c:	12078e63          	beqz	a5,800067a8 <virtio_disk_init+0x1dc>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80006670:	100017b7          	lui	a5,0x10001
    80006674:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    80006678:	100017b7          	lui	a5,0x10001
    8000667c:	04478793          	addi	a5,a5,68 # 10001044 <_entry-0x6fffefbc>
    80006680:	439c                	lw	a5,0(a5)
    80006682:	2781                	sext.w	a5,a5
    80006684:	12079a63          	bnez	a5,800067b8 <virtio_disk_init+0x1ec>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80006688:	100017b7          	lui	a5,0x10001
    8000668c:	03478793          	addi	a5,a5,52 # 10001034 <_entry-0x6fffefcc>
    80006690:	439c                	lw	a5,0(a5)
    80006692:	2781                	sext.w	a5,a5
  if(max == 0)
    80006694:	12078a63          	beqz	a5,800067c8 <virtio_disk_init+0x1fc>
  if(max < NUM)
    80006698:	471d                	li	a4,7
    8000669a:	12f77f63          	bgeu	a4,a5,800067d8 <virtio_disk_init+0x20c>
  disk.desc = kalloc();
    8000669e:	ffffa097          	auipc	ra,0xffffa
    800066a2:	4aa080e7          	jalr	1194(ra) # 80000b48 <kalloc>
    800066a6:	00021497          	auipc	s1,0x21
    800066aa:	3aa48493          	addi	s1,s1,938 # 80027a50 <disk>
    800066ae:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    800066b0:	ffffa097          	auipc	ra,0xffffa
    800066b4:	498080e7          	jalr	1176(ra) # 80000b48 <kalloc>
    800066b8:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    800066ba:	ffffa097          	auipc	ra,0xffffa
    800066be:	48e080e7          	jalr	1166(ra) # 80000b48 <kalloc>
    800066c2:	87aa                	mv	a5,a0
    800066c4:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    800066c6:	6088                	ld	a0,0(s1)
    800066c8:	12050063          	beqz	a0,800067e8 <virtio_disk_init+0x21c>
    800066cc:	00021717          	auipc	a4,0x21
    800066d0:	38c73703          	ld	a4,908(a4) # 80027a58 <disk+0x8>
    800066d4:	10070a63          	beqz	a4,800067e8 <virtio_disk_init+0x21c>
    800066d8:	10078863          	beqz	a5,800067e8 <virtio_disk_init+0x21c>
  memset(disk.desc, 0, PGSIZE);
    800066dc:	6605                	lui	a2,0x1
    800066de:	4581                	li	a1,0
    800066e0:	ffffa097          	auipc	ra,0xffffa
    800066e4:	654080e7          	jalr	1620(ra) # 80000d34 <memset>
  memset(disk.avail, 0, PGSIZE);
    800066e8:	00021497          	auipc	s1,0x21
    800066ec:	36848493          	addi	s1,s1,872 # 80027a50 <disk>
    800066f0:	6605                	lui	a2,0x1
    800066f2:	4581                	li	a1,0
    800066f4:	6488                	ld	a0,8(s1)
    800066f6:	ffffa097          	auipc	ra,0xffffa
    800066fa:	63e080e7          	jalr	1598(ra) # 80000d34 <memset>
  memset(disk.used, 0, PGSIZE);
    800066fe:	6605                	lui	a2,0x1
    80006700:	4581                	li	a1,0
    80006702:	6888                	ld	a0,16(s1)
    80006704:	ffffa097          	auipc	ra,0xffffa
    80006708:	630080e7          	jalr	1584(ra) # 80000d34 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    8000670c:	100017b7          	lui	a5,0x10001
    80006710:	4721                	li	a4,8
    80006712:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80006714:	4098                	lw	a4,0(s1)
    80006716:	100017b7          	lui	a5,0x10001
    8000671a:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    8000671e:	40d8                	lw	a4,4(s1)
    80006720:	100017b7          	lui	a5,0x10001
    80006724:	08e7a223          	sw	a4,132(a5) # 10001084 <_entry-0x6fffef7c>
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80006728:	649c                	ld	a5,8(s1)
    8000672a:	0007869b          	sext.w	a3,a5
    8000672e:	10001737          	lui	a4,0x10001
    80006732:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80006736:	9781                	srai	a5,a5,0x20
    80006738:	10001737          	lui	a4,0x10001
    8000673c:	08f72a23          	sw	a5,148(a4) # 10001094 <_entry-0x6fffef6c>
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80006740:	689c                	ld	a5,16(s1)
    80006742:	0007869b          	sext.w	a3,a5
    80006746:	10001737          	lui	a4,0x10001
    8000674a:	0ad72023          	sw	a3,160(a4) # 100010a0 <_entry-0x6fffef60>
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    8000674e:	9781                	srai	a5,a5,0x20
    80006750:	10001737          	lui	a4,0x10001
    80006754:	0af72223          	sw	a5,164(a4) # 100010a4 <_entry-0x6fffef5c>
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80006758:	10001737          	lui	a4,0x10001
    8000675c:	4785                	li	a5,1
    8000675e:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80006760:	00f48c23          	sb	a5,24(s1)
    80006764:	00f48ca3          	sb	a5,25(s1)
    80006768:	00f48d23          	sb	a5,26(s1)
    8000676c:	00f48da3          	sb	a5,27(s1)
    80006770:	00f48e23          	sb	a5,28(s1)
    80006774:	00f48ea3          	sb	a5,29(s1)
    80006778:	00f48f23          	sb	a5,30(s1)
    8000677c:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80006780:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80006784:	100017b7          	lui	a5,0x10001
    80006788:	0727a823          	sw	s2,112(a5) # 10001070 <_entry-0x6fffef90>
}
    8000678c:	60e2                	ld	ra,24(sp)
    8000678e:	6442                	ld	s0,16(sp)
    80006790:	64a2                	ld	s1,8(sp)
    80006792:	6902                	ld	s2,0(sp)
    80006794:	6105                	addi	sp,sp,32
    80006796:	8082                	ret
    panic("could not find virtio disk");
    80006798:	00002517          	auipc	a0,0x2
    8000679c:	fc850513          	addi	a0,a0,-56 # 80008760 <etext+0x760>
    800067a0:	ffffa097          	auipc	ra,0xffffa
    800067a4:	dc0080e7          	jalr	-576(ra) # 80000560 <panic>
    panic("virtio disk FEATURES_OK unset");
    800067a8:	00002517          	auipc	a0,0x2
    800067ac:	fd850513          	addi	a0,a0,-40 # 80008780 <etext+0x780>
    800067b0:	ffffa097          	auipc	ra,0xffffa
    800067b4:	db0080e7          	jalr	-592(ra) # 80000560 <panic>
    panic("virtio disk should not be ready");
    800067b8:	00002517          	auipc	a0,0x2
    800067bc:	fe850513          	addi	a0,a0,-24 # 800087a0 <etext+0x7a0>
    800067c0:	ffffa097          	auipc	ra,0xffffa
    800067c4:	da0080e7          	jalr	-608(ra) # 80000560 <panic>
    panic("virtio disk has no queue 0");
    800067c8:	00002517          	auipc	a0,0x2
    800067cc:	ff850513          	addi	a0,a0,-8 # 800087c0 <etext+0x7c0>
    800067d0:	ffffa097          	auipc	ra,0xffffa
    800067d4:	d90080e7          	jalr	-624(ra) # 80000560 <panic>
    panic("virtio disk max queue too short");
    800067d8:	00002517          	auipc	a0,0x2
    800067dc:	00850513          	addi	a0,a0,8 # 800087e0 <etext+0x7e0>
    800067e0:	ffffa097          	auipc	ra,0xffffa
    800067e4:	d80080e7          	jalr	-640(ra) # 80000560 <panic>
    panic("virtio disk kalloc");
    800067e8:	00002517          	auipc	a0,0x2
    800067ec:	01850513          	addi	a0,a0,24 # 80008800 <etext+0x800>
    800067f0:	ffffa097          	auipc	ra,0xffffa
    800067f4:	d70080e7          	jalr	-656(ra) # 80000560 <panic>

00000000800067f8 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    800067f8:	7159                	addi	sp,sp,-112
    800067fa:	f486                	sd	ra,104(sp)
    800067fc:	f0a2                	sd	s0,96(sp)
    800067fe:	eca6                	sd	s1,88(sp)
    80006800:	e8ca                	sd	s2,80(sp)
    80006802:	e4ce                	sd	s3,72(sp)
    80006804:	e0d2                	sd	s4,64(sp)
    80006806:	fc56                	sd	s5,56(sp)
    80006808:	f85a                	sd	s6,48(sp)
    8000680a:	f45e                	sd	s7,40(sp)
    8000680c:	f062                	sd	s8,32(sp)
    8000680e:	ec66                	sd	s9,24(sp)
    80006810:	1880                	addi	s0,sp,112
    80006812:	8a2a                	mv	s4,a0
    80006814:	8bae                	mv	s7,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80006816:	00c52c83          	lw	s9,12(a0)
    8000681a:	001c9c9b          	slliw	s9,s9,0x1
    8000681e:	1c82                	slli	s9,s9,0x20
    80006820:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    80006824:	00021517          	auipc	a0,0x21
    80006828:	35450513          	addi	a0,a0,852 # 80027b78 <disk+0x128>
    8000682c:	ffffa097          	auipc	ra,0xffffa
    80006830:	40c080e7          	jalr	1036(ra) # 80000c38 <acquire>
  for(int i = 0; i < 3; i++){
    80006834:	4981                	li	s3,0
  for(int i = 0; i < NUM; i++){
    80006836:	44a1                	li	s1,8
      disk.free[i] = 0;
    80006838:	00021b17          	auipc	s6,0x21
    8000683c:	218b0b13          	addi	s6,s6,536 # 80027a50 <disk>
  for(int i = 0; i < 3; i++){
    80006840:	4a8d                	li	s5,3
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80006842:	00021c17          	auipc	s8,0x21
    80006846:	336c0c13          	addi	s8,s8,822 # 80027b78 <disk+0x128>
    8000684a:	a0ad                	j	800068b4 <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    8000684c:	00fb0733          	add	a4,s6,a5
    80006850:	00070c23          	sb	zero,24(a4) # 10001018 <_entry-0x6fffefe8>
    idx[i] = alloc_desc();
    80006854:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    80006856:	0207c563          	bltz	a5,80006880 <virtio_disk_rw+0x88>
  for(int i = 0; i < 3; i++){
    8000685a:	2905                	addiw	s2,s2,1
    8000685c:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    8000685e:	05590f63          	beq	s2,s5,800068bc <virtio_disk_rw+0xc4>
    idx[i] = alloc_desc();
    80006862:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    80006864:	00021717          	auipc	a4,0x21
    80006868:	1ec70713          	addi	a4,a4,492 # 80027a50 <disk>
    8000686c:	87ce                	mv	a5,s3
    if(disk.free[i]){
    8000686e:	01874683          	lbu	a3,24(a4)
    80006872:	fee9                	bnez	a3,8000684c <virtio_disk_rw+0x54>
  for(int i = 0; i < NUM; i++){
    80006874:	2785                	addiw	a5,a5,1
    80006876:	0705                	addi	a4,a4,1
    80006878:	fe979be3          	bne	a5,s1,8000686e <virtio_disk_rw+0x76>
    idx[i] = alloc_desc();
    8000687c:	57fd                	li	a5,-1
    8000687e:	c19c                	sw	a5,0(a1)
      for(int j = 0; j < i; j++)
    80006880:	03205163          	blez	s2,800068a2 <virtio_disk_rw+0xaa>
        free_desc(idx[j]);
    80006884:	f9042503          	lw	a0,-112(s0)
    80006888:	00000097          	auipc	ra,0x0
    8000688c:	cc2080e7          	jalr	-830(ra) # 8000654a <free_desc>
      for(int j = 0; j < i; j++)
    80006890:	4785                	li	a5,1
    80006892:	0127d863          	bge	a5,s2,800068a2 <virtio_disk_rw+0xaa>
        free_desc(idx[j]);
    80006896:	f9442503          	lw	a0,-108(s0)
    8000689a:	00000097          	auipc	ra,0x0
    8000689e:	cb0080e7          	jalr	-848(ra) # 8000654a <free_desc>
    sleep(&disk.free[0], &disk.vdisk_lock);
    800068a2:	85e2                	mv	a1,s8
    800068a4:	00021517          	auipc	a0,0x21
    800068a8:	1c450513          	addi	a0,a0,452 # 80027a68 <disk+0x18>
    800068ac:	ffffc097          	auipc	ra,0xffffc
    800068b0:	a48080e7          	jalr	-1464(ra) # 800022f4 <sleep>
  for(int i = 0; i < 3; i++){
    800068b4:	f9040613          	addi	a2,s0,-112
    800068b8:	894e                	mv	s2,s3
    800068ba:	b765                	j	80006862 <virtio_disk_rw+0x6a>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800068bc:	f9042503          	lw	a0,-112(s0)
    800068c0:	00451693          	slli	a3,a0,0x4

  if(write)
    800068c4:	00021797          	auipc	a5,0x21
    800068c8:	18c78793          	addi	a5,a5,396 # 80027a50 <disk>
    800068cc:	00a50713          	addi	a4,a0,10
    800068d0:	0712                	slli	a4,a4,0x4
    800068d2:	973e                	add	a4,a4,a5
    800068d4:	01703633          	snez	a2,s7
    800068d8:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    800068da:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    800068de:	01973823          	sd	s9,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    800068e2:	6398                	ld	a4,0(a5)
    800068e4:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800068e6:	0a868613          	addi	a2,a3,168
    800068ea:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    800068ec:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    800068ee:	6390                	ld	a2,0(a5)
    800068f0:	00d605b3          	add	a1,a2,a3
    800068f4:	4741                	li	a4,16
    800068f6:	c598                	sw	a4,8(a1)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    800068f8:	4805                	li	a6,1
    800068fa:	01059623          	sh	a6,12(a1)
  disk.desc[idx[0]].next = idx[1];
    800068fe:	f9442703          	lw	a4,-108(s0)
    80006902:	00e59723          	sh	a4,14(a1)

  disk.desc[idx[1]].addr = (uint64) b->data;
    80006906:	0712                	slli	a4,a4,0x4
    80006908:	963a                	add	a2,a2,a4
    8000690a:	058a0593          	addi	a1,s4,88
    8000690e:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80006910:	0007b883          	ld	a7,0(a5)
    80006914:	9746                	add	a4,a4,a7
    80006916:	40000613          	li	a2,1024
    8000691a:	c710                	sw	a2,8(a4)
  if(write)
    8000691c:	001bb613          	seqz	a2,s7
    80006920:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80006924:	00166613          	ori	a2,a2,1
    80006928:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    8000692c:	f9842583          	lw	a1,-104(s0)
    80006930:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80006934:	00250613          	addi	a2,a0,2
    80006938:	0612                	slli	a2,a2,0x4
    8000693a:	963e                	add	a2,a2,a5
    8000693c:	577d                	li	a4,-1
    8000693e:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    80006942:	0592                	slli	a1,a1,0x4
    80006944:	98ae                	add	a7,a7,a1
    80006946:	03068713          	addi	a4,a3,48
    8000694a:	973e                	add	a4,a4,a5
    8000694c:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80006950:	6398                	ld	a4,0(a5)
    80006952:	972e                	add	a4,a4,a1
    80006954:	01072423          	sw	a6,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80006958:	4689                	li	a3,2
    8000695a:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    8000695e:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80006962:	010a2223          	sw	a6,4(s4)
  disk.info[idx[0]].b = b;
    80006966:	01463423          	sd	s4,8(a2)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    8000696a:	6794                	ld	a3,8(a5)
    8000696c:	0026d703          	lhu	a4,2(a3)
    80006970:	8b1d                	andi	a4,a4,7
    80006972:	0706                	slli	a4,a4,0x1
    80006974:	96ba                	add	a3,a3,a4
    80006976:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    8000697a:	0330000f          	fence	rw,rw

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    8000697e:	6798                	ld	a4,8(a5)
    80006980:	00275783          	lhu	a5,2(a4)
    80006984:	2785                	addiw	a5,a5,1
    80006986:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    8000698a:	0330000f          	fence	rw,rw

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    8000698e:	100017b7          	lui	a5,0x10001
    80006992:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    80006996:	004a2783          	lw	a5,4(s4)
    sleep(b, &disk.vdisk_lock);
    8000699a:	00021917          	auipc	s2,0x21
    8000699e:	1de90913          	addi	s2,s2,478 # 80027b78 <disk+0x128>
  while(b->disk == 1) {
    800069a2:	4485                	li	s1,1
    800069a4:	01079c63          	bne	a5,a6,800069bc <virtio_disk_rw+0x1c4>
    sleep(b, &disk.vdisk_lock);
    800069a8:	85ca                	mv	a1,s2
    800069aa:	8552                	mv	a0,s4
    800069ac:	ffffc097          	auipc	ra,0xffffc
    800069b0:	948080e7          	jalr	-1720(ra) # 800022f4 <sleep>
  while(b->disk == 1) {
    800069b4:	004a2783          	lw	a5,4(s4)
    800069b8:	fe9788e3          	beq	a5,s1,800069a8 <virtio_disk_rw+0x1b0>
  }

  disk.info[idx[0]].b = 0;
    800069bc:	f9042903          	lw	s2,-112(s0)
    800069c0:	00290713          	addi	a4,s2,2
    800069c4:	0712                	slli	a4,a4,0x4
    800069c6:	00021797          	auipc	a5,0x21
    800069ca:	08a78793          	addi	a5,a5,138 # 80027a50 <disk>
    800069ce:	97ba                	add	a5,a5,a4
    800069d0:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    800069d4:	00021997          	auipc	s3,0x21
    800069d8:	07c98993          	addi	s3,s3,124 # 80027a50 <disk>
    800069dc:	00491713          	slli	a4,s2,0x4
    800069e0:	0009b783          	ld	a5,0(s3)
    800069e4:	97ba                	add	a5,a5,a4
    800069e6:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    800069ea:	854a                	mv	a0,s2
    800069ec:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    800069f0:	00000097          	auipc	ra,0x0
    800069f4:	b5a080e7          	jalr	-1190(ra) # 8000654a <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    800069f8:	8885                	andi	s1,s1,1
    800069fa:	f0ed                	bnez	s1,800069dc <virtio_disk_rw+0x1e4>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    800069fc:	00021517          	auipc	a0,0x21
    80006a00:	17c50513          	addi	a0,a0,380 # 80027b78 <disk+0x128>
    80006a04:	ffffa097          	auipc	ra,0xffffa
    80006a08:	2e8080e7          	jalr	744(ra) # 80000cec <release>
}
    80006a0c:	70a6                	ld	ra,104(sp)
    80006a0e:	7406                	ld	s0,96(sp)
    80006a10:	64e6                	ld	s1,88(sp)
    80006a12:	6946                	ld	s2,80(sp)
    80006a14:	69a6                	ld	s3,72(sp)
    80006a16:	6a06                	ld	s4,64(sp)
    80006a18:	7ae2                	ld	s5,56(sp)
    80006a1a:	7b42                	ld	s6,48(sp)
    80006a1c:	7ba2                	ld	s7,40(sp)
    80006a1e:	7c02                	ld	s8,32(sp)
    80006a20:	6ce2                	ld	s9,24(sp)
    80006a22:	6165                	addi	sp,sp,112
    80006a24:	8082                	ret

0000000080006a26 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80006a26:	1101                	addi	sp,sp,-32
    80006a28:	ec06                	sd	ra,24(sp)
    80006a2a:	e822                	sd	s0,16(sp)
    80006a2c:	e426                	sd	s1,8(sp)
    80006a2e:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80006a30:	00021497          	auipc	s1,0x21
    80006a34:	02048493          	addi	s1,s1,32 # 80027a50 <disk>
    80006a38:	00021517          	auipc	a0,0x21
    80006a3c:	14050513          	addi	a0,a0,320 # 80027b78 <disk+0x128>
    80006a40:	ffffa097          	auipc	ra,0xffffa
    80006a44:	1f8080e7          	jalr	504(ra) # 80000c38 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80006a48:	100017b7          	lui	a5,0x10001
    80006a4c:	53b8                	lw	a4,96(a5)
    80006a4e:	8b0d                	andi	a4,a4,3
    80006a50:	100017b7          	lui	a5,0x10001
    80006a54:	d3f8                	sw	a4,100(a5)

  __sync_synchronize();
    80006a56:	0330000f          	fence	rw,rw

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80006a5a:	689c                	ld	a5,16(s1)
    80006a5c:	0204d703          	lhu	a4,32(s1)
    80006a60:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80006a64:	04f70863          	beq	a4,a5,80006ab4 <virtio_disk_intr+0x8e>
    __sync_synchronize();
    80006a68:	0330000f          	fence	rw,rw
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80006a6c:	6898                	ld	a4,16(s1)
    80006a6e:	0204d783          	lhu	a5,32(s1)
    80006a72:	8b9d                	andi	a5,a5,7
    80006a74:	078e                	slli	a5,a5,0x3
    80006a76:	97ba                	add	a5,a5,a4
    80006a78:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    80006a7a:	00278713          	addi	a4,a5,2
    80006a7e:	0712                	slli	a4,a4,0x4
    80006a80:	9726                	add	a4,a4,s1
    80006a82:	01074703          	lbu	a4,16(a4)
    80006a86:	e721                	bnez	a4,80006ace <virtio_disk_intr+0xa8>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80006a88:	0789                	addi	a5,a5,2
    80006a8a:	0792                	slli	a5,a5,0x4
    80006a8c:	97a6                	add	a5,a5,s1
    80006a8e:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    80006a90:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80006a94:	ffffc097          	auipc	ra,0xffffc
    80006a98:	8c4080e7          	jalr	-1852(ra) # 80002358 <wakeup>

    disk.used_idx += 1;
    80006a9c:	0204d783          	lhu	a5,32(s1)
    80006aa0:	2785                	addiw	a5,a5,1
    80006aa2:	17c2                	slli	a5,a5,0x30
    80006aa4:	93c1                	srli	a5,a5,0x30
    80006aa6:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    80006aaa:	6898                	ld	a4,16(s1)
    80006aac:	00275703          	lhu	a4,2(a4)
    80006ab0:	faf71ce3          	bne	a4,a5,80006a68 <virtio_disk_intr+0x42>
  }

  release(&disk.vdisk_lock);
    80006ab4:	00021517          	auipc	a0,0x21
    80006ab8:	0c450513          	addi	a0,a0,196 # 80027b78 <disk+0x128>
    80006abc:	ffffa097          	auipc	ra,0xffffa
    80006ac0:	230080e7          	jalr	560(ra) # 80000cec <release>
}
    80006ac4:	60e2                	ld	ra,24(sp)
    80006ac6:	6442                	ld	s0,16(sp)
    80006ac8:	64a2                	ld	s1,8(sp)
    80006aca:	6105                	addi	sp,sp,32
    80006acc:	8082                	ret
      panic("virtio_disk_intr status");
    80006ace:	00002517          	auipc	a0,0x2
    80006ad2:	d4a50513          	addi	a0,a0,-694 # 80008818 <etext+0x818>
    80006ad6:	ffffa097          	auipc	ra,0xffffa
    80006ada:	a8a080e7          	jalr	-1398(ra) # 80000560 <panic>
	...

0000000080007000 <_trampoline>:
    80007000:	14051073          	csrw	sscratch,a0
    80007004:	02000537          	lui	a0,0x2000
    80007008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000700a:	0536                	slli	a0,a0,0xd
    8000700c:	02153423          	sd	ra,40(a0)
    80007010:	02253823          	sd	sp,48(a0)
    80007014:	02353c23          	sd	gp,56(a0)
    80007018:	04453023          	sd	tp,64(a0)
    8000701c:	04553423          	sd	t0,72(a0)
    80007020:	04653823          	sd	t1,80(a0)
    80007024:	04753c23          	sd	t2,88(a0)
    80007028:	f120                	sd	s0,96(a0)
    8000702a:	f524                	sd	s1,104(a0)
    8000702c:	fd2c                	sd	a1,120(a0)
    8000702e:	e150                	sd	a2,128(a0)
    80007030:	e554                	sd	a3,136(a0)
    80007032:	e958                	sd	a4,144(a0)
    80007034:	ed5c                	sd	a5,152(a0)
    80007036:	0b053023          	sd	a6,160(a0)
    8000703a:	0b153423          	sd	a7,168(a0)
    8000703e:	0b253823          	sd	s2,176(a0)
    80007042:	0b353c23          	sd	s3,184(a0)
    80007046:	0d453023          	sd	s4,192(a0)
    8000704a:	0d553423          	sd	s5,200(a0)
    8000704e:	0d653823          	sd	s6,208(a0)
    80007052:	0d753c23          	sd	s7,216(a0)
    80007056:	0f853023          	sd	s8,224(a0)
    8000705a:	0f953423          	sd	s9,232(a0)
    8000705e:	0fa53823          	sd	s10,240(a0)
    80007062:	0fb53c23          	sd	s11,248(a0)
    80007066:	11c53023          	sd	t3,256(a0)
    8000706a:	11d53423          	sd	t4,264(a0)
    8000706e:	11e53823          	sd	t5,272(a0)
    80007072:	11f53c23          	sd	t6,280(a0)
    80007076:	140022f3          	csrr	t0,sscratch
    8000707a:	06553823          	sd	t0,112(a0)
    8000707e:	00853103          	ld	sp,8(a0)
    80007082:	02053203          	ld	tp,32(a0)
    80007086:	01053283          	ld	t0,16(a0)
    8000708a:	00053303          	ld	t1,0(a0)
    8000708e:	12000073          	sfence.vma
    80007092:	18031073          	csrw	satp,t1
    80007096:	12000073          	sfence.vma
    8000709a:	8282                	jr	t0

000000008000709c <userret>:
    8000709c:	12000073          	sfence.vma
    800070a0:	18051073          	csrw	satp,a0
    800070a4:	12000073          	sfence.vma
    800070a8:	02000537          	lui	a0,0x2000
    800070ac:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800070ae:	0536                	slli	a0,a0,0xd
    800070b0:	02853083          	ld	ra,40(a0)
    800070b4:	03053103          	ld	sp,48(a0)
    800070b8:	03853183          	ld	gp,56(a0)
    800070bc:	04053203          	ld	tp,64(a0)
    800070c0:	04853283          	ld	t0,72(a0)
    800070c4:	05053303          	ld	t1,80(a0)
    800070c8:	05853383          	ld	t2,88(a0)
    800070cc:	7120                	ld	s0,96(a0)
    800070ce:	7524                	ld	s1,104(a0)
    800070d0:	7d2c                	ld	a1,120(a0)
    800070d2:	6150                	ld	a2,128(a0)
    800070d4:	6554                	ld	a3,136(a0)
    800070d6:	6958                	ld	a4,144(a0)
    800070d8:	6d5c                	ld	a5,152(a0)
    800070da:	0a053803          	ld	a6,160(a0)
    800070de:	0a853883          	ld	a7,168(a0)
    800070e2:	0b053903          	ld	s2,176(a0)
    800070e6:	0b853983          	ld	s3,184(a0)
    800070ea:	0c053a03          	ld	s4,192(a0)
    800070ee:	0c853a83          	ld	s5,200(a0)
    800070f2:	0d053b03          	ld	s6,208(a0)
    800070f6:	0d853b83          	ld	s7,216(a0)
    800070fa:	0e053c03          	ld	s8,224(a0)
    800070fe:	0e853c83          	ld	s9,232(a0)
    80007102:	0f053d03          	ld	s10,240(a0)
    80007106:	0f853d83          	ld	s11,248(a0)
    8000710a:	10053e03          	ld	t3,256(a0)
    8000710e:	10853e83          	ld	t4,264(a0)
    80007112:	11053f03          	ld	t5,272(a0)
    80007116:	11853f83          	ld	t6,280(a0)
    8000711a:	7928                	ld	a0,112(a0)
    8000711c:	10200073          	sret
	...
