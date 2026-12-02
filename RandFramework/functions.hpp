class TRGM   { // TAG

    class common { // CATEGORY
        file = "RandFramework\functions\common";

        class isAceLoaded {};
        class isCbaLoaded {};

        class setMilitiaSkill {};
        class debugDotMarker {};
        class CountSpentPoints {};
        class AddToDirection {}; //Can add degrees to direction to calcuate final direction
        class addPlayerActionPersistent {};
        class createVehicleCrewSide {}; //crew a vehicle on a given side (not the vehicle config side)
        class loadingStep {}; //start-up progress: to the RPT, chat only in debug mode
    };

    class location { // CATEGORY
        file = "RandFramework\functions\location";

        class directionToText {};
        class getLocationName {};

    };

    class transport { // CATEGORY
        file = "RandFramework\functions\transport";

        class isOnlyBoardCrewOnboard {};
        class checkMissionIdActive {};

        class commsPilotToVehicle{};
        class commsSide{};
        class commsHQ{};
        

        class selectLZ{};
        class selectLzCreateBolckedAreaMarker{};
        class selectLzOnMapClick{};

        class addTransportActions{};
        class addTransportActionsVehicle{};
        class addTransportActionsPlayer{};

        class getTransportName{};


        class flyToLz{};
        class flyToBase{};

        class flyToRopeInsert{};
        class ropeHover{};
        class ropeDescend{};
        class ropeZipDown{};
        class ropePoints{};
        
        class helicopterIsFlying{};
    };

    
    class civillians { // CATEGORY
        file = "RandFramework\functions\civillians";

        class badCivInitialize{};
        class badCivApplyAssingnedArmament{};
        class badCivSearch{};
        class badCivTurnHostile{};
        class badCivLoop{};
        class badCivAddSearchAction{};
        class badCivRemoveSearchAction{};
    };

    class missionSetup {
        file = "RandFramework\functions\missionSetup";
        class mission18DebugSet{};
    };

    class enemyUnits {
        file = "RandFramework\functions\enemyUnits";
        class CreateUnit{};
        class SpawnPatrolUnit{};
        class callEnemiesToPos{};
    };

    class patrolPaterns {
        file = "RandFramework\functions\patrolPaterns";
        class BackForthPatrol{};
        class BuildingPatrol{};
        class RadiusPatrol{};
    }
};  