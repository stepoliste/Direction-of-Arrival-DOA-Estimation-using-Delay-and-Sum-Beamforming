function gm = geomean(vector)
    % Check if the vector is empty
    if isempty(vector)
        error('Input vector is empty.');
    end
    
    % Compute the product of all elements in the vector
    product = 1;
    n = length(vector);
    for i = 1:n
        product = product * vector(i);
    end
    
    % Compute the geometric mean
    gm = product^(1/n);
end
