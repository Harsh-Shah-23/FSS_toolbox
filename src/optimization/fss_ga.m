function [xbest, fbest, hist] = fss_ga(fun, lb, ub, opts)
%FSS_GA  Real-coded GA: tournament selection, SBX crossover, polynomial mutation, elitism.
%   opts: nPop,nGen,nElite,pc,etaC,etaM,tourn,seed,verbose,x0 (optional seed rows).
lb = lb(:).'; ub = ub(:).'; n = numel(lb); N = opts.nPop; T = opts.nGen; ne = opts.nElite;
fss_setSeed(opts.seed);
X = lb + rand(N,n).*(ub-lb);
if isfield(opts,'x0') && ~isempty(opts.x0)
    k = min(size(opts.x0,1), N); X(1:k,:) = min(max(opts.x0(1:k,:), lb), ub);
end
J = zeros(N,1); for i = 1:N, J(i) = fun(X(i,:)); end
nEval = N; hist.best = zeros(T,1); hist.mean = zeros(T,1); hist.nEval = zeros(T,1);
pm = 1/n;
for gen = 1:T
    [~, order] = sort(J); XE = X(order(1:ne),:); JE = J(order(1:ne));
    idx = zeros(N,1);
    for i = 1:N
        cc = randi(N, opts.tourn, 1); [~, k] = min(J(cc)); idx(i) = cc(k);
    end
    M = X(idx,:); C = M;
    for i = 1:2:N-1
        if rand < opts.pc
            p1 = M(i,:); p2 = M(i+1,:); u = rand(1,n);
            bq = (2*u).^(1/(opts.etaC+1)); mk = u > 0.5; bq(mk) = (1./(2*(1-u(mk)))).^(1/(opts.etaC+1));
            sw = rand(1,n) < 0.5; bq(sw) = 1;
            C(i,:) = 0.5*((1+bq).*p1 + (1-bq).*p2); C(i+1,:) = 0.5*((1-bq).*p1 + (1+bq).*p2);
        end
    end
    R = rand(N,n) < pm; u = rand(N,n); dl = zeros(N,n); a = u < 0.5;
    dl(a) = (2*u(a)).^(1/(opts.etaM+1)) - 1; dl(~a) = 1 - (2*(1-u(~a))).^(1/(opts.etaM+1));
    C = C + R.*dl.*repmat(ub-lb, N, 1);
    C = min(max(C, repmat(lb,N,1)), repmat(ub,N,1));
    JC = zeros(N,1); for i = 1:N, JC(i) = fun(C(i,:)); end
    nEval = nEval + N;
    [~, wo] = sort(JC, 'descend'); C(wo(1:ne),:) = XE; JC(wo(1:ne)) = JE;
    X = C; J = JC;
    hist.best(gen) = min(J); hist.mean(gen) = mean(J); hist.nEval(gen) = nEval;
    if opts.verbose && (mod(gen,10)==0 || gen==1), fprintf('  GA  gen %3d/%d  best J = %.4g\n', gen, T, min(J)); end
end
[fbest, ib] = min(J); xbest = X(ib,:);
end
