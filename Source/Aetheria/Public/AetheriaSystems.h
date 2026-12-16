#pragma once
#include "CoreMinimal.h"
#include "UObject/NoExportTypes.h"
#include "AetheriaSystems.generated.h"

UENUM(BlueprintType)
enum class EAetheriaBossRarity : uint8 { Common, Uncommon, Rare, Epic, Legendary, Mythical, Divine, Primordial };
UENUM(BlueprintType)
enum class EAetheriaBossRank : uint8 { E, D, C, B, A, S, SS, SSS, EX };
UENUM(BlueprintType)
enum class EBoundProgression : uint8 { Dormant, Awakened, Resonant, Sovereign, Transcendent };

USTRUCT(BlueprintType)
struct FAetheriaPersonality
{
    GENERATED_BODY()
    UPROPERTY(EditAnywhere, BlueprintReadWrite) float FearOfDeath = 20.f;
    UPROPERTY(EditAnywhere, BlueprintReadWrite) float Pride = 50.f;
    UPROPERTY(EditAnywhere, BlueprintReadWrite) float Intelligence = 50.f;
    UPROPERTY(EditAnywhere, BlueprintReadWrite) float Cunning = 50.f;
    UPROPERTY(EditAnywhere, BlueprintReadWrite) float Willpower = 50.f;
    UPROPERTY(EditAnywhere, BlueprintReadWrite) float Greed = 20.f;
    UPROPERTY(EditAnywhere, BlueprintReadWrite) float Loyalty = 50.f;
    UPROPERTY(EditAnywhere, BlueprintReadWrite) float Hatred = 10.f;
    UPROPERTY(EditAnywhere, BlueprintReadWrite) float Desperation = 0.f;
    UPROPERTY(EditAnywhere, BlueprintReadWrite) float SelfPreservation = 50.f;
};

USTRUCT(BlueprintType)
struct FAetheriaDivinityState
{
    GENERATED_BODY()
    UPROPERTY(EditAnywhere, BlueprintReadWrite) FName ActiveDivinityId;
    UPROPERTY(EditAnywhere, BlueprintReadWrite) TArray<FName> SealedDivinityIds;
    bool CanActivate(FName CandidateId, bool bOldDispositionResolved) const
    {
        return !CandidateId.IsNone() && (ActiveDivinityId.IsNone() || bOldDispositionResolved);
    }
};

UCLASS(BlueprintType)
class AETHERIA_API UAetheriaRuleLibrary : public UObject
{
    GENERATED_BODY()
public:
    UFUNCTION(BlueprintPure, Category="Aetheria|Binding")
    static float CalculateBindingChance(float RitualQuality, float Charisma, float Wisdom, float Intelligence, float Willpower, float ArcaneAffinity, float Luck, float EntityWill, float VesselMismatch);
    UFUNCTION(BlueprintPure, Category="Aetheria|Binding")
    static float CalculateMercyRequestChance(float BaseChance, const FAetheriaPersonality& Mind);
};
