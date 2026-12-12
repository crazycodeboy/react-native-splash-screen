import React, {useEffect, useState} from 'react';
import {Pressable, StyleSheet, Text, View} from 'react-native';
import SplashScreen from 'react-native-splash-screen';

export default function App() {
  const [taps, setTaps] = useState(0);

  // The native entry point already showed the splash. For an app with
  // async startup, mount this screen (or an error screen) when ready.
  useEffect(() => {
    SplashScreen.hide();
  }, []);

  return (
    <View style={styles.screen}>
      <Text style={styles.title}>Welcome home</Text>
      <Text style={styles.detail}>Tap below to check that the splash is gone.</Text>
      <Pressable
        accessibilityRole="button"
        accessibilityLabel={`Taps ${taps}`}
        onPress={() => setTaps(count => count + 1)}
        style={({pressed}) => [styles.button, pressed && styles.pressed]}>
        <Text style={styles.label}>Taps {taps}</Text>
      </Pressable>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: {flex: 1, backgroundColor: '#F2F9F9', alignItems: 'center', justifyContent: 'center', padding: 24},
  title: {color: '#14394C', fontSize: 32, fontWeight: '700'},
  detail: {color: '#3C606A', fontSize: 16, textAlign: 'center', marginVertical: 18},
  button: {backgroundColor: '#126D6C', borderRadius: 12, paddingVertical: 16, paddingHorizontal: 36},
  pressed: {backgroundColor: '#14394C'},
  label: {color: '#FFFFFF', fontWeight: '600', fontSize: 18},
});
