.pragma library

// GET request; done(xhr) is called when the answer arrives and the owner is still alive. The owner passes
// an array that holds its pending requests and cancels them with cancelAll when it is destroyed: otherwise
// the callback of a late answer writes to a destroyed object ("Cannot read property … of null").
function get(pending, url, done) {
    var x = new XMLHttpRequest(), req = { xhr: x, live: true };
    pending.push(req);
    x.onreadystatechange = function () {
        if (x.readyState !== XMLHttpRequest.DONE || !req.live) return;
        req.live = false;
        pending.splice(pending.indexOf(req), 1);
        done(x);
    };
    x.open("GET", url);
    x.send();
}

function cancelAll(pending) {
    pending.forEach(function (req) { req.live = false; req.xhr.abort() });
    pending.length = 0;
}
