function t001_l20_worker(inputs,scratch,out,id)
% Called in a new MATLAB process for each case. No model edits.
r=struct('case_id',id,'status','STARTED','stage','admission','error','');
try
    wrapper=fileparts(mfilename('fullpath'));
    cd(scratch); restoredefaultpath;
    addpath(wrapper,'-begin'); addpath(inputs,'-begin');
    r.pre=t001_inventory(inputs);
    r.matlab=version; r.release=version('-release'); r.arch=computer;
    r.os=system_dependent('getos'); r.products=ver;
    r.simulink_license=license('test','Simulink');
    r.optimization_license=license('test','Optimization_Toolbox');
    r.warning_state=warning('query','all');
    assert(r.simulink_license && ~isempty(ver('simulink')),'T001:Simulink','Simulink unavailable.');
    for name={'controller','sys','plot_result'}
        n=name{1};
        assert(strcmpi(which(n),fullfile(inputs,[n '.m'])),'T001:PathShadow','Unexpected resolution for %s',n);
    end
    % File generation only in private scratch, not in the read-only original directory.
    cg=fullfile(scratch,['codegen_' id]); ca=fullfile(scratch,['cache_' id]);
    mkdir(cg); mkdir(ca);
    Simulink.fileGenControl('set','CacheFolder',ca,'CodeGenFolder',cg);
    r.stage='load_model';
    m='chap4_2sim';
    load_system(fullfile(inputs,[m '.slx']));
    assert(strcmpi(get_param(m,'FileName'),fullfile(inputs,[m '.slx'])),'T001:ModelPath','Unexpected model path.');
    p={'StartTime','StopTime','Solver','SolverType','FixedStep','MaxStep','RelTol','AbsTol',...
       'SaveTime','TimeSaveName','SaveOutput','OutputSaveName','SaveFormat','ReturnWorkspaceOutputs'};
    for k=1:numel(p), r.settings.(p{k})=get_param(m,p{k}); end
    assert(str2double(r.settings.StartTime)==0 && str2double(r.settings.StopTime)==20 && ...
        strcmp(r.settings.Solver,'ode3') && strcmp(r.settings.SolverType,'Fixed-step') && ...
        str2double(r.settings.FixedStep)==.01 && strcmp(r.settings.ReturnWorkspaceOutputs,'off') && ...
        strcmp(r.settings.SaveFormat,'Array') && strcmp(r.settings.SaveTime,'on') && ...
        strcmp(r.settings.TimeSaveName,'tout'),'T001:Settings','Unexpected original settings.');
    params=fieldnames(get_param(m,'ObjectParameters'));
    cb=params(endsWith(params,'Fcn'));
    r.callbacks=struct;
    for k=1:numel(cb)
        v=get_param(m,cb{k});
        if ischar(v), r.callbacks.(cb{k})=v; end
    end
    ctrl=[m '/S-Function']; plant=[m '/S-Function1'];
    dc=[m '/Demux']; dp=[m '/Demux1'];
    assert(strcmp(get_param(ctrl,'FunctionName'),'controller') && strcmp(get_param(plant,'FunctionName'),'sys'));
    assert(strcmp(get_param(dc,'Outputs'),'2') && strcmp(get_param(dp,'Outputs'),'2'));
    assert(isempty(find_system(m,'BlockType','Saturate')) && isempty(find_system(m,'BlockType','RateLimiter')));
    c=get_param(ctrl,'PortHandles'); p=get_param(plant,'PortHandles');
    d=get_param(dc,'PortHandles'); f=get_param(dp,'PortHandles');
    assert(src(p.Inport(1))==d.Outport(1) && src(c.Inport(1))==f.Outport(1));
    assert(src(d.Inport(1))==c.Outport(1) && src(f.Inport(1))==p.Outport(1));
    vars={'t','y','y1','utol','q_dq'};
    clock=get_param([m '/Clock'],'PortHandles');
    sources=[clock.Outport(1),f.Outport(1),d.Outport(2),d.Outport(1),f.Outport(2)];
    blocks=find_system(m,'SearchDepth',1,'BlockType','ToWorkspace');
    assert(numel(blocks)==5,'T001:LogCount','Unexpected workspace block count.');
    r.logs=struct;
    for k=1:numel(vars)
        n=vars{k};
        hit=blocks(cellfun(@(b)strcmp(get_param(b,'VariableName'),n),blocks));
        assert(numel(hit)==1,'T001:LogBlock','Missing/duplicate logger %s',n);
        h=get_param(hit{1},'PortHandles'); assert(src(h.Inport(1))==sources(k),'T001:Wire','Logger wire mismatch.');
        s=struct('block',hit{1},'format',get_param(hit{1},'SaveFormat'),...
            'sample_time',get_param(hit{1},'SampleTime'),'decimation',get_param(hit{1},'Decimation'),...
            'max_points',get_param(hit{1},'MaxDataPoints'));
        assert(strcmp(s.format,'Array') && str2double(s.sample_time)==-1 && ...
            str2double(s.decimation)==1 && isinf(str2double(s.max_points)),'T001:Logging','Logger settings mismatch.');
        r.logs.(n)=s;
    end
    r.direct_wire_verified=true;
    t001_json(fullfile(out,'preflight.json'),r);
    if strcmp(id,'COMPILE')
        r.stage='compile';
        feval(m,[],[],[],'compile');
        term=onCleanup(@()feval(m,[],[],[],'term'));
        b={ctrl,plant,dc,dp}; keys={'controller','plant','demux','demux1'};
        expectIn={13,4,38,23}; expectOut={38,23,[4 34],[13 10]};
        for k=1:4
            w=get_param(b{k},'CompiledPortWidths');
            r.compiled.(keys{k})=w;
        end
        for k=1:4
            w=r.compiled.(keys{k});
            assert(isequal(w.Inport(:)',expectIn{k}) && isequal(w.Outport(:)',expectOut{k}),...
              'T001:CompiledWidth','Compiled port width mismatch at %s',b{k});
        end
        clear term;
    elseif any(strcmp(id,{'L20','L20_REPEAT'}))
        r.stage='simulate';
        % Original ReturnWorkspaceOutputs=off. Do not set parameters or reset legacy globals.
        evalin('base','sim(''chap4_2sim'');');
        r.stage='capture';
        raw=collect();
        save(fullfile(out,'raw.mat'),'-struct','raw','-v7.3');
        r.raw_sha256=t001_sha256(fullfile(out,'raw.mat'));
        r.stage='validate';
        names={'t','tout','y','y1','utol','q_dq'};
        widths=[1 1 13 34 4 10]; N=2001;
        for k=1:numel(names)
            n=names{k};
            assert(isfield(raw,n),'T001:MissingLog','Missing %s',n);
            v=raw.(n); r.dimensions.(n)=size(v);
            assert(isnumeric(v)&&isreal(v)&&isequal(size(v),[N widths(k)])&&all(isfinite(v(:))),...
                'T001:InvalidLog','Invalid size or nonfinite log %s',n);
        end
        grid=(0:2000)'*.01;
        assert(all(diff(raw.t)>0)&&max(abs(raw.t-grid))<=1e-9 && isequal(raw.t,raw.tout),...
            'T001:Alignment','Incomplete horizon, clock/tout mismatch or unexpected time grid.');
        r.actual_stop=raw.t(end);
        r.alignment='Fixed-step grid and exact clock/tout, matching rows and inherited no-decimation loggers; Array has no independent per-signal timestamps.';
        r.torque_source='utol direct controller-to-plant wire, no command substitution on capped cases';
        r.stage='metrics';
        metrics=t001_metrics(raw.t,raw.y(:,1:4),raw.y(:,5:8),raw.y1(:,11:14),...
            raw.y1(:,15:18),raw.y1(:,[19 19 20 20]),raw.utol,20);
        t001_json(fullfile(out,'metrics.json'),metrics);
    else
        error('T001:Case','Unsupported case.');
    end
    r.stage='post_hash';
    r.post=t001_inventory(inputs);
    r.status='PASS'; t001_json(fullfile(out,'receipt.json'),r);
    bdclose(m);
catch ME
    r.status='FAIL'; r.error=getReport(ME,'extended','hyperlinks','off');
    try, r.post=t001_inventory(inputs); catch E, r.integrity_error=E.message; end
    % Preserve any partial workspace variables, explicitly not validated raw data.
    try
        raw=collect();
        if ~isempty(fieldnames(raw)) && ~isfile(fullfile(out,'raw.mat'))
            save(fullfile(out,'partial_unvalidated.mat'),'-struct','raw','-v7.3');
            r.partial_sha256=t001_sha256(fullfile(out,'partial_unvalidated.mat'));
        end
    catch E, r.partial_error=E.message; end
    t001_json(fullfile(out,'receipt.json'),r);
    rethrow(ME);
end
end
function p=src(in)
l=get_param(in,'Line'); assert(l~=-1,'T001:Wire','Unconnected input.');
p=get_param(l,'SrcPortHandle');
while p==-1
    l=get_param(l,'LineParent'); assert(l~=-1,'T001:Wire','No source port.');
    p=get_param(l,'SrcPortHandle');
end
end
function a=collect()
a=struct;
for name={'t','tout','y','y1','utol','q_dq','yout'}
    n=name{1};
    if evalin('base',sprintf('exist(''%s'',''var'')',n))
        a.(n)=evalin('base',n);
    end
end
end
