double lin_interp(double xdata[], IntermediateState ydata[], int N, IntermediateState x) {
    double y;
    
    if(xdata[0] >= x) {
        y = ydata[0];
    } else if(x >= xdata[N-1]) {
        y = ydata[N];
    }
    for(int j = 0; j < N-1; j++) {
        if(x>xdata[j] && x<xdata[j+1]) {
            y = (1 - x)*xdata[j] + x*xdata[j+1];
        }
    }
    return y;
}