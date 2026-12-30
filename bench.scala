//> using scala 3.3.9
//> using dep org.typelevel::cats-effect:3.7.2
import cats.effect.IO
import cats.effect.unsafe.implicits.global
import scala.io.Source
object Bench:
  def replay(data:Array[Int]):Array[Int] =
    val out=new Array[Int](data.length/3)
    val slots=new Array[Int](64)
    var phase,round,lead,majority,pending,done,decisions,i=0
    while i<data.length do
      val op=data(i)
      val x=data(i+1)
      val y=data(i+2)
      if op<20 then
        op match
          case 1 => phase=1; pending=x
          case 3 => phase=2
          case 4 => phase=3
          case 7 => decisions+=1
          case 8 => pending+=1
          case 9 => slots(x)=y
          case 10 if slots(x) != -1 => pending-=1; done+=1; slots(x) = -1
          case 11 => slots(x) = -2
          case 12 => phase=4
          case _ => ()
        out(i/3)=phase*100000000+pending*1000000+done*10000+decisions*100+slots(x)
      else
        op match
          case 20 | 21 | 22 =>
            if op==20 then {round=0; lead=0}
            if op!=22 then round+=1
            phase=1-y
            majority=x/2+1
            java.util.Arrays.fill(slots,0)
          case 23 => phase=1
          case 24 =>
            if phase==1 then
              slots(x)+=1
              if slots(x)>=majority then {lead=x; phase=2}
          case 25 => require(phase==2); phase=3
        out(i/3)=round*10000+phase*100+lead
      i+=3
    out
  def main(args:Array[String]):Unit =
    val data=scala.util.Using.resource(Source.fromFile(args(0)))(_.mkString.trim.split("\\s+").map(_.toInt))
    def run()=IO.delay(replay(data)).unsafeRunSync()
    println(run().mkString(" "))
    if args.length>1 then
      var sink=0
      def window(seconds:Int,min:Int):Long =
        val start=System.nanoTime()
        var n=0
        var dt=0L
        while n<min || dt<seconds*1000000000L do
          val a=run()
          sink ^= a(n%a.length)
          n+=1
          dt=System.nanoTime()-start
        n*1000000000L/dt
      window(5,10000)
      val samples=Array.tabulate(30000){ i =>
        val start=System.nanoTime()
        val a=run()
        val dt=System.nanoTime()-start
        sink ^= a(i%a.length)
        dt
      }.sorted
      val rates=Array.fill(5)(window(10,1))
      println(s"${samples(14999)} ${samples(29699)} ${samples.last} ${rates.mkString(" ")} $sink")
