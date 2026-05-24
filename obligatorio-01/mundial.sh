#!/bin/bash

cat << "EOF"
  ___________________________
 |             |             |
 |___          |          ___|
 |_  |         |         |  _|
.| | |.       ,|.       .| | |.
|| | | )     ( | )     ( | | ||
'|_| |'       `|'       `| |_|'
 |___|         |         |___|
 |             |             |
 |_____________|_____________|
 Lucía Noria - XXXXXX
 Nahuel Ramírez - XXXXXX
 Obligatorio 1 - Taller de Tecnologias 1
EOF

pedirNoVacio() {

    read valor

    while [ -z "$valor" ]
    do
        read -p "No puede quedar vacío: " valor
    done

    echo "$valor"
}

equipoExiste() {

    equipo=$1

    if grep -q "^EQUIPO:$equipo$" "$archivo"
    then
        return 0    
    else
        return 1
    fi
}

pedirNumero() {

    read valor

    while ! [[ "$valor" =~ ^[0-9]+$ ]]
    do
        read -p "Ingrese un numero valido: " valor
    done

    echo "$valor"
}

archivo="mundial.txt"
if [ ! -f "$archivo" ]; then
    echo "CAMPEON:Argentina" > "$archivo"
    echo "EQUIPO:Argentina" >> "$archivo"
    echo "EQUIPO:Francia" >> "$archivo"
    echo "EQUIPO:Brasil" >> "$archivo"
    echo "EQUIPO:Uruguay" >> "$archivo"
fi

partidosJugados=0

listarEquipos() {
    echo "----- EQUIPOS -----"
    grep "^EQUIPO:" "$archivo" | cut -d ":" -f2
}

mostrarCampeon() {
    echo "----- CAMPEON ACTUAL -----"
    grep "^CAMPEON:" "$archivo" | cut -d ":" -f2
}

registrarEquipo() {

    cantidad=$(grep "^EQUIPO:" "$archivo" | wc -l)

    if [ "$cantidad" -ge 15 ]; then
        echo "No se pueden registrar mas de 15 equipos"
        return
    fi

    echo "Ingrese nombre del equipo:"
    equipo=$(pedirNoVacio)

    if equipoExiste "$equipo"
    then
        echo "El equipo ya existe"
    else
        echo "EQUIPO:$equipo" >> "$archivo"

        echo "Equipo registrado correctamente"
    fi
    
}

registrarPartido() {

    echo "Ingrese equipo 1:"
    equipo1=$(pedirNoVacio)

    while ! equipoExiste "$equipo1"
    do
        echo "Equipo inexistente:"
        equipo1=$(pedirNoVacio)
    done

    echo "Ingrese goles de $equipo1:"
    goles1=$(pedirNumero)


    echo "Ingrese equipo 2:"
    equipo2=$(pedirNoVacio)

    while ! equipoExiste "$equipo2"
    do
        echo "Equipo inexistente:"
        equipo2=$(pedirNoVacio)
    done

    echo "Ingrese goles de $equipo2:"
    goles2=$(pedirNumero)

    echo "PARTIDO:$equipo1 $goles1 $equipo2 $goles2" >> "$archivo"

    partidosJugados=$((partidosJugados + 1))

    campeon=$(grep "^CAMPEON:" "$archivo" | cut -d ":" -f2)

    if [ "$equipo1" = "$campeon" ] || [ "$equipo2" = "$campeon" ]
    then

        if [ "$equipo1" = "$campeon" ] && [ "$goles2" -gt "$goles1" ]
        then
            nuevoCampeon="$equipo2"

        elif [ "$equipo2" = "$campeon" ] && [ "$goles1" -gt "$goles2" ]
        then
            nuevoCampeon="$equipo1"

        else
            nuevoCampeon=""
        fi


        if [ -n "$nuevoCampeon" ]
        then
            sed -i "s/^CAMPEON:.*/CAMPEON:$nuevoCampeon/" "$archivo"
        fi
    fi

    echo "Partido registrado correctamente"
}

verHistorial() {

    cantidad=$(grep "^PARTIDO:" "$archivo" | wc -l)

    if [ "$cantidad" -eq 0 ]; then
        echo "No hay partidos registrados"
    else
        echo "----- HISTORIAL -----"
        grep "^PARTIDO:" "$archivo" | cut -d ":" -f2
    fi
}

buscarEquipo() {

    echo "Ingrese nombre del equipo:"
    equipo=$(pedirNoVacio)

    if equipoExiste "$equipo"
    then
        echo "El equipo esta registrado"
    else
        echo "El equipo no existe"
    fi
}

cantidadPartidos() {
    echo "Cantidad total de partidos jugados: $partidosJugados"
}

opcion=0

while true
do

    echo ""
    echo "----- GESTOR DEL MUNDIAL -----"
    echo "1 - Listar equipos"
    echo "2 - Mostrar campeon actual"
    echo "3 - Registrar equipo"
    echo "4 - Registrar partido"
    echo "5 - Ver historial de partidos"
    echo "6 - Buscar equipo"
    echo "7 - Cantidad de partidos jugados"
    echo "8 - Salir"

    read opcion

    case $opcion in

        1)
            listarEquipos
        ;;

        2)
            mostrarCampeon
        ;;

        3)
            registrarEquipo
        ;;

        4)
            registrarPartido
        ;;

        5)
            verHistorial
        ;;

        6)
            buscarEquipo
        ;;

        7)
            cantidadPartidos
        ;;

        8)
            echo "Saliendo del sistema..."
            break
        ;;

        *)
            echo "Opcion invalida"
        ;;

    esac

done
