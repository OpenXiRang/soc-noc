package MeshSocTb;

import ConfigReg::*;
import GetPut::*;
import Vector::*;
import Noc::*;

(* synthesize *)
module mkMeshSocTb(Empty);
  Mesh#(2, 2) topo = Mesh;
  Network#(4, 32) net <- mkNetwork(topo);
  Reg#(Bit#(8)) step <- mkConfigReg(0);
  Reg#(Bit#(16)) cyc <- mkConfigReg(0);

  rule tick;
    cyc <= cyc + 1;
    if (cyc > 2000) begin $display("TIMEOUT MeshSocTb"); $finish(1); end
  endrule

  rule send (step == 0);
    net.inject[0].put(Pkt { dest: 3, src: 0, payload: 32'hCAFE_2026 });
    step <= 1;
  endrule

  rule recv (step == 1);
    let p <- net.deliver[3].get;
    if (p.payload != 32'hCAFE_2026 || p.src != 0 || p.dest != 3) begin
      $display("FAIL MeshSocTb got payload=%08h src=%0d dst=%0d", p.payload, p.src, p.dest);
      $finish(1);
    end
    step <= 2;
  endrule

  rule done (step == 2);
    $display("PASS soc-noc: 2x2 XY-routed Mesh NoC packet delivery verified in %0d cycles", cyc);
    $finish(0);
  endrule
endmodule

endpackage
