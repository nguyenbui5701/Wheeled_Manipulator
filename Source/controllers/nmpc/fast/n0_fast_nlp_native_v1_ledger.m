classdef n0_fast_nlp_native_v1_ledger < handle
 % §54-C1: independent native entry counters. Never reset a used ledger.
 properties (SetAccess=private)
  T=zeros(1,5); A=zeros(1,5); R=zeros(1,5);
  success=zeros(1,5); failed=zeros(1,5);
  fatal=false; reason=''; first=[]; started=false; clock=[];
 end
 properties (Access=private)
  emit; prefix
 end
 methods
  function self=n0_fast_nlp_native_v1_ledger(emit,prefix)
   self.emit=emit; self.prefix=prefix;
  end
  function start(self)
   assert(~self.started&&~self.fatal&&sum(self.T)==0);
   self.clock=tic; self.started=true;
  end
  function enter(self,k)
   % FIRST action at callback entry, before conversion, context/cache or AD.
   self.T(k)=self.T(k)+1;
   reason='';
   if self.fatal, reason='LATCHED';
   elseif ~self.started, reason='PRESTART';
   elseif sum(self.A)>=20000, reason='BUDGET_EXHAUSTED';
   elseif toc(self.clock)>=60, reason='WALL_EXHAUSTED';
   end
   if ~isempty(reason)
    self.R(k)=self.R(k)+1;
    self.latch(reason,k);
    error('NATIVE:Refused','Native request refused: %s',reason);
   end
   self.A(k)=self.A(k)+1;
  end
  function complete(self,k)
   self.checkLive();
   self.success(k)=self.success(k)+1;
  end
  function fail(self,k,E)
   self.failed(k)=self.failed(k)+1;
   reason=E.identifier; if isempty(reason), reason='NATIVE:OracleException'; end
   self.latch(reason,k);
  end
  function checkLive(self)
   assert(self.started&&~self.fatal,'NATIVE:Latched','No work after fatal latch');
   if toc(self.clock)>=60
    self.latch('WALL_EXHAUSTED',0);
    error('NATIVE:Wall','Wall limit exhausted');
   end
  end
  function latch(self,reason,k)
   if self.fatal, return; end
   self.fatal=true; self.reason=reason;
   self.first=struct('reason',reason,'oracle',k,'T',self.T,'A',self.A,'R',self.R,'success',self.success,'failed',self.failed);
   % Set latch before I/O; publication failure cannot reopen numerical path.
   self.emit([self.prefix '_fatal.json'],self.first);
  end
  function v=snapshot(self)
   v=struct('T',self.T,'A',self.A,'R',self.R,'success',self.success,'failed',self.failed,'fatal',self.fatal,'reason',self.reason,'first',self.first,'started',self.started,'elapsed_s',0);
   if self.started, v.elapsed_s=toc(self.clock); end
   v.reconciled=all(self.T==self.A+self.R)&&all(self.A==self.success+self.failed)&&sum(self.A)<=20000;
   v.eligible=v.reconciled&&sum(self.T)<=20000&&sum(self.R)==0&&~self.fatal&&self.started;
  end
 end
end
