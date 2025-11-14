let vehs = []
let cats = []
let costs = []
let labels = []
let menuu = 0
let cates = []
let curCat = -2
let curVeh = -2
let seats= 0
let max = 0
let cursname=  ''
let cost = 0
let curcolor = 0
let typs = []
window.addEventListener('message', function(event) {
    const data = event.data;
    if (data.action === "openShop") {
        vehs = []
        cats = []
        costs = []
        labels = []
        typs = []
        this.document.getElementById("menu").style.display = "block"
        this.document.getElementById("cbt").innerHTML = '<div class="btn" id="closeBtn" onclick="closemenu()">X</div>'
        const cont = document.getElementById("cont");
        cont.innerHTML = "";
        data.vehicles.forEach(v => {
            vehs.push(v.model);
            labels.push(v.label);
            costs.push(v.price);
            cats.push(v.cat);
            typs.push(v.type)
        });
        console.log(typs)
        cates = data.categories
        for (i=0; i<data.categories.length; i++){
            this.document.getElementById("cont").innerHTML+='<div class="cell" onclick=showveh("'+data.categories[i]+'")>'+data.categories[i]+'</div>'
        }

    }
    if (data.action=="setveh"){
        seats = data.seats
        max = data.maxSpeed
        cursname = data.curSName
        cost = data.cost
        stats()
    }

});


function stats(){
    if (menuu==1){
        document.getElementById('statics').style.display = "block"
        for (i=0; i<vehs.length; i++){
            if (curVeh==vehs[i] && cats[i]==curCat){
                document.getElementById("cattab").innerHTML = '&nbsp; &nbsp; &nbsp;'+curCat
                document.getElementById("vehtab").innerHTML = '&nbsp; &nbsp; &nbsp;'+labels[i]
                document.getElementById("seatstab").innerHTML = '&nbsp; &nbsp; &nbsp;'+seats
                document.getElementById("maxtab").innerHTML = '&nbsp; &nbsp; &nbsp;'+max
                document.getElementById("sname").innerHTML = cursname
                document.getElementById("costtab").innerHTML = '&nbsp; &nbsp;'+costs[i] + '$'
            }
        }
    } else {
        document.getElementById('statics').style.display = "none"
    }
}
const cont = document.getElementById('cont');
const leftBtn = document.getElementById('leftBtn');
const rightBtn = document.getElementById('rightBtn');
const closeBtn = document.getElementById('closeBtn');

let scrollPosition = 0; 
const scrollAmount = 200;

rightBtn.addEventListener('click', () => {
    scrollPosition += scrollAmount;
    if(scrollPosition > cont.scrollWidth - cont.parentElement.clientWidth){
        scrollPosition = cont.scrollWidth - cont.parentElement.clientWidth;
    }
    cont.style.transform = `translateX(-${scrollPosition}px)`;
});

leftBtn.addEventListener('click', () => {
    scrollPosition -= scrollAmount;
    if(scrollPosition < 0) scrollPosition = 0;
    cont.style.transform = `translateX(-${scrollPosition}px)`;
});

closeBtn.addEventListener('click', closemenu);

function closemenu() {
    document.getElementById("menu").style.display = "none"
    fetch(`https://${GetParentResourceName()}/closeMenu`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({}),
    });
}

function categ(){
    menuu= 0
    stats()
    document.getElementById("cont").innerHTML=''
    for (i=0; i<cates.length; i++){
        document.getElementById("cont").innerHTML+='<div class="cell" onclick=showveh("'+cates[i]+'")>'+cates[i]+'</div>'
    }
    document.getElementById("cbt").innerHTML = '<div class="btn" id="closeBtn" onclick="closemenu()">X</div>'
}

function showveh(cate){
    scrollPosition = 0;
    document.getElementById("cont").style.transform = `translateX(0px)`;
    menuu = 1
    document.getElementById("cont").innerHTML=""
    curCat = cate
    for (i=0; i<vehs.length; i++){
        if (cate==cats[i]){
            document.getElementById("cont").innerHTML += '<div class="cell" onclick="spawn(\'' + vehs[i] + '\')">' + labels[i] + '<div class="cost">$' + costs[i] + '</div></div>';
        }
    }
    document.getElementById("cbt").innerHTML = '<div class="btn" id="closeBtn" onclick="categ()">X</div>'
}

function spawn(veh){
    stats()
        scrollPosition = 0;
    document.getElementById("cont").style.transform = `translateX(0px)`;
    curVeh = veh
    fetch(`https://${GetParentResourceName()}/spawnveh`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({veh}),
    });
}

function color(index){
    curcolor = index
    fetch(`https://${GetParentResourceName()}/setcolor`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({curcolor}),
    });
}

function buy(n){
    for (i=0; i<vehs.length; i++){
        if (curVeh==vehs[i] && cats[i]==curCat){
            let v = vehs[i]
            let c = costs[i]
            let typ = typs[i]
            console.log(typ)
            closemenu()
            fetch(`https://${GetParentResourceName()}/buy`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json; charset=UTF-8',
                },
                body: JSON.stringify({v, c, n, typ}),
            });
        }
    }
}
let payment = 0
function buymenu(x){
    if (x==0){
        document.getElementById("buym").style.display = "block";
    }
    if (x==1){
        document.getElementById("buym").style.display = "none";
        pay(0)
    }
    if (x==2){
        document.getElementById("buym").style.display = "none";
    }
}

function pay(c){
    payment = c
    if (payment==0){
        document.getElementById("pm").style.display = "block"; 
    }
    if (payment==1){
        document.getElementById("pm").style.display = "none"; 
        buy(1)
    }
    if (payment==2){
        document.getElementById("pm").style.display = "none"; 
        buy(2)
    }

}