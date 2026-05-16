"""
Analyseur de squat basé sur le code du repo GitHub
Intègre la logique exacte du notebook Jupyter
"""

import cv2
import mediapipe as mp
import numpy as np
from typing import Dict, List, Tuple, Optional


class SquatAnalyzerGitHub:
    """Analyseur de squat avec logique du repo GitHub"""
    
    def __init__(self):
        # Initialiser MediaPipe Pose
        self.mp_pose = mp.solutions.pose
        self.mp_drawing = mp.solutions.drawing_utils
        self.pose = self.mp_pose.Pose(
            min_detection_confidence=0.5,
            min_tracking_confidence=0.5
        )
        
        # Variables de comptage (du repo GitHub)
        self.counter = 0
        self.stage = None
        self.min_ang = 0
        self.max_ang = 0
        self.min_ang_hip = 0
        self.max_ang_hip = 0
        self.angle_min = []
        self.angle_min_hip = []
    
    def calculate_angle(self, a: List[float], b: List[float], c: List[float]) -> float:
        """
        Calcul d'angle entre 3 points (du repo GitHub)
        Args:
            a, b, c: Points [x, y] où b est le sommet
        Returns:
            Angle en degrés
        """
        a = np.array(a)
        b = np.array(b)
        c = np.array(c)
        
        radians = np.arctan2(c[1]-b[1], c[0]-b[0]) - \
                  np.arctan2(a[1]-b[1], a[0]-b[0])
        angle = np.abs(radians * 180.0 / np.pi)
        
        if angle > 180.0:
            angle = 360 - angle
        
        return angle
    
    def rescale_frame(self, frame, percent=50):
        """Redimensionner frame (du repo GitHub)"""
        width = int(frame.shape[1] * percent / 100)
        height = int(frame.shape[0] * percent / 100)
        dim = (width, height)
        return cv2.resize(frame, dim, interpolation=cv2.INTER_AREA)
    
    def check_hip_landmark(self, landmarks) -> bool:
        """
        Vérifie si le landmark de hanche est détecté
        Returns:
            True si hip landmark visible, False sinon
        """
        hip = landmarks[self.mp_pose.PoseLandmark.RIGHT_HIP.value]
        return hip.visibility > 0.7
    
    def calculate_position_score(self, landmarks) -> float:
        """
        Calcule le score de positionnement pour calibration
        Retourne 0 si hip landmark non détecté
        """
        # Vérifier d'abord si hip est visible
        if not self.check_hip_landmark(landmarks):
            return 0.0
        
        score = 0.0
        
        # Vérifier visibilité des landmarks clés
        key_landmarks = [
            self.mp_pose.PoseLandmark.RIGHT_SHOULDER,
            self.mp_pose.PoseLandmark.RIGHT_HIP,
            self.mp_pose.PoseLandmark.RIGHT_KNEE,
            self.mp_pose.PoseLandmark.RIGHT_ANKLE,
        ]
        
        visible_count = 0
        for lm in key_landmarks:
            if landmarks[lm.value].visibility > 0.7:
                visible_count += 1
        
        # Score basé sur visibilité (40 points max)
        score += (visible_count / len(key_landmarks)) * 40
        
        # Score basé sur position centrée (30 points max)
        hip = landmarks[self.mp_pose.PoseLandmark.RIGHT_HIP.value]
        if 0.3 < hip.x < 0.7:
            score += 30
        
        # Score basé sur taille dans le cadre (30 points max)
        shoulder = landmarks[self.mp_pose.PoseLandmark.RIGHT_SHOULDER.value]
        ankle = landmarks[self.mp_pose.PoseLandmark.RIGHT_ANKLE.value]
        body_height = abs(shoulder.y - ankle.y)
        
        if 0.5 < body_height < 0.8:
            score += 30
        
        return min(score, 100.0)
    
    def analyze_frame(self, frame) -> Optional[Dict]:
        """
        Analyse complète d'une frame (logique du repo GitHub)
        """
        # Convertir BGR -> RGB
        image = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
        image.flags.writeable = False
        
        # Détecter pose
        results = self.pose.process(image)
        
        if not results.pose_landmarks:
            return None
        
        landmarks = results.pose_landmarks.landmark
        h, w, _ = frame.shape
        
        # Extraire coordonnées (du repo GitHub - RIGHT side)
        shoulder = [
            landmarks[self.mp_pose.PoseLandmark.RIGHT_SHOULDER.value].x * w,
            landmarks[self.mp_pose.PoseLandmark.RIGHT_SHOULDER.value].y * h
        ]
        hip = [
            landmarks[self.mp_pose.PoseLandmark.RIGHT_HIP.value].x * w,
            landmarks[self.mp_pose.PoseLandmark.RIGHT_HIP.value].y * h
        ]
        knee = [
            landmarks[self.mp_pose.PoseLandmark.RIGHT_KNEE.value].x * w,
            landmarks[self.mp_pose.PoseLandmark.RIGHT_KNEE.value].y * h
        ]
        ankle = [
            landmarks[self.mp_pose.PoseLandmark.RIGHT_ANKLE.value].x * w,
            landmarks[self.mp_pose.PoseLandmark.RIGHT_ANKLE.value].y * h
        ]
        
        # Calculer angles (du repo GitHub)
        angle_knee = self.calculate_angle(hip, knee, ankle)
        angle_hip = self.calculate_angle(shoulder, hip, knee)
        
        # Ajouter aux listes
        self.angle_min.append(angle_knee)
        self.angle_min_hip.append(angle_hip)
        
        # Logique de comptage (du repo GitHub)
        if angle_knee > 169:
            self.stage = "up"
        if angle_knee <= 90 and self.stage == "up":
            self.stage = "down"
            self.counter += 1
            
            # Calculer min/max
            self.min_ang = min(self.angle_min)
            self.max_ang = max(self.angle_min)
            self.min_ang_hip = min(self.angle_min_hip)
            self.max_ang_hip = max(self.angle_min_hip)
            
            # Reset listes
            self.angle_min = []
            self.angle_min_hip = []
        
        # Calculer angles finaux
        knee_angle_final = 180 - angle_knee
        hip_angle_final = 180 - angle_hip
        
        return {
            'repetitions': self.counter,
            'stage': self.stage if self.stage else 'up',
            'knee_angle': round(angle_knee, 2),
            'hip_angle': round(angle_hip, 2),
            'min_knee_angle': self.min_ang,
            'min_hip_angle': self.min_ang_hip,
            'landmarks': results.pose_landmarks
        }
    
    def draw_landmarks(self, image, landmarks):
        """Dessiner landmarks (du repo GitHub)"""
        self.mp_drawing.draw_landmarks(
            image,
            landmarks,
            self.mp_pose.POSE_CONNECTIONS,
            self.mp_drawing.DrawingSpec(color=(0, 0, 255), thickness=2, circle_radius=1),
            self.mp_drawing.DrawingSpec(color=(0, 255, 0), thickness=2, circle_radius=1)
        )
        return image
    
    def reset_counter(self):
        """Réinitialiser compteur"""
        self.counter = 0
        self.stage = None
        self.angle_min = []
        self.angle_min_hip = []
        self.min_ang = 0
        self.max_ang = 0
        self.min_ang_hip = 0
        self.max_ang_hip = 0
    
    def close(self):
        """Libérer ressources"""
        self.pose.close()


def main():
    """Test avec webcam"""
    analyzer = SquatAnalyzerGitHub()
    cap = cv2.VideoCapture(0)
    
    print("=== Squat Analyzer GitHub ===")
    print("Appuyez sur 'q' pour quitter")
    print("Appuyez sur 'r' pour réinitialiser")
    print()
    
    while cap.isOpened():
        ret, frame = cap.read()
        if not ret:
            break
        
        # Analyser frame
        result = analyzer.analyze_frame(frame)
        
        if result:
            # Dessiner landmarks
            image = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
            image = analyzer.draw_landmarks(image, result['landmarks'])
            image = cv2.cvtColor(image, cv2.COLOR_RGB2BGR)
            
            # Afficher infos
            cv2.rectangle(image, (20, 20), (200, 90), (0, 0, 0), -1)
            cv2.putText(image, f"Repetition : {result['repetitions']}", 
                       (30, 40), cv2.FONT_HERSHEY_SIMPLEX, 0.4, (255, 255, 255), 1)
            cv2.putText(image, f"Knee angle : {result['min_knee_angle']}", 
                       (30, 60), cv2.FONT_HERSHEY_SIMPLEX, 0.4, (255, 255, 255), 1)
            cv2.putText(image, f"Hip angle : {result['min_hip_angle']}", 
                       (30, 80), cv2.FONT_HERSHEY_SIMPLEX, 0.4, (255, 255, 255), 1)
            
            cv2.imshow('Squat Analyzer', image)
        else:
            cv2.imshow('Squat Analyzer', frame)
        
        key = cv2.waitKey(10) & 0xFF
        if key == ord('q'):
            break
        elif key == ord('r'):
            analyzer.reset_counter()
            print("Compteur réinitialisé")
    
    cap.release()
    cv2.destroyAllWindows()
    analyzer.close()


if __name__ == '__main__':
    main()
