function [part1,part2] = bisection_spectral(A,xy,picture)
% bisection_spectral : Spectral partition of a graph.
%
% D.P & O.S for the "HPC Course" at USI and
%                   "HPC Lab for CSE" at ETH Zuric
%
% [part1,part2] = bisection_spectral(A) returns a partition of the n vertices
%                 of A into two lists part1 and part2 according to the
%                 spectral bisection algorithm of Simon et al:
%                 Label the vertices with the components of the Fiedler vector
%                 (the second eigenvector of the Laplacian matrix) and partition
%                 them around the median value or 0.



% disp(' ');
% disp(' HPC Lab at USI:   ');
% disp(' Implement spectral bisection');
% disp(' ');


    % Step 1: Construct the graph Laplacian
    n = size(A,1);

    % Convert to an unweighted adjacency matrix
    A = spones(sparse(A));

    % Remove self-loops
    A = A - spdiags(diag(A),0,n,n);

    D = spdiags(sum(A,2),0,n,n);
    L = D - A;

    % Handle very small graphs
    if n <= 2
        part1 = 1:ceil(n/2);
        part2 = ceil(n/2)+1:n;
        return;
    end

    % Step 2: Calculate the two smallest eigenpairs
    opts.tol = 1e-10;
    opts.maxit = 1000;

    [V,E,flag] = eigs(L,2,-1e-6,opts);

    if flag ~= 0
        error('Spectral bisection: eigs did not converge');
    end

    % Sort the eigenvalues in ascending order
    [~,idx] = sort(diag(E),'ascend');

    % Step 3: Extract the Fiedler eigenvector
    v2 = V(:,idx(2));

    % Step 4: Partition around the median
    [part1,part2] = partition(v2,1);

    % Visualize the partition if requested
    if picture == 1
        gplotpart(A,xy,part1);
        title('Spectral bisection');
    end

end



% <<<< Dummy implementation to generate a partitioning
% n = size(A,1);
% map = zeros(n,1);
% map(1:round((n/2))) = 0; 
% map((round((n/2))+1):n) = 1;
% [part1,part2] = other(map);

% if picture == 1
%     gplotpart(A,xy,part1);
%     title('Spectral bisection (dummy) using the Fiedler Eigenvector');
% end

% Dummy implementation to generate a partitioning >>>>
