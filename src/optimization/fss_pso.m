function [xbest, fbest, hist] = fss_pso(fun, lb, ub, opts)
%FSS_PSO  Particle swarm optimisation (inertia weight, linear decrease w0 -> w1), box constraints.
%   opts: nPop,nIter,w0,w1,c1,c2,seed,verbose,x0 (optional seed rows). hist: best, mean, nEval per iteration.
lb = lb(:).'; ub = ub(:).'; n = numel(lb); N = opts.nPop; T = opts.nIter;
fss_setSeed(opts.seed);
X = lb + rand(N,n).*(ub-lb);
if isfield(opts,'x0') && ~isempty(opts.x0)
    k = min(size(opts.x0,1), N); X(1:k,:) = min(max(opts.x0(1:k,:), lb), ub);
end
vmax = 0.2*(ub-lb); V = 0.1*(ub-lb).*(2*rand(N,n)-1);
J = zeros(N,1); for i = 1:N, J(i) = fun(X(i,:)); end
nEval = N; P = X; PJ = J; [fbest, ib] = min(PJ); xbest = P(ib,:);
hist.best = zeros(T,1); hist.mean = zeros(T,1); hist.nEval = zeros(T,1);
for it = 1:T
    w = opts.w0 - (opts.w0-opts.w1)*(it-1)/max(T-1,1);
    V = w*V + opts.c1*rand(N,n).*(P - X) + opts.c2*rand(N,n).*(repmat(xbest,N,1) - X);
    V = max(-vmax, min(vmax, V)); X = X + V;
    lo = X < lb; hi = X > ub;
    X = min(max(X, lb), ub); V(lo | hi) = -0.5*V(lo | hi);
    for i = 1:N
        J(i) = fun(X(i,:));
        if J(i) < PJ(i), PJ(i) = J(i); P(i,:) = X(i,:); end
    end
    nEval = nEval + N;
    [fb, ib] = min(PJ); if fb < fbest, fbest = fb; xbest = P(ib,:); end
    hist.best(it) = fbest; hist.mean(it) = mean(J); hist.nEval(it) = nEval;
    if opts.verbose && (mod(it,10)==0 || it==1), fprintf('  PSO it %3d/%d  best J = %.4g\n', it, T, fbest); end
end
end
