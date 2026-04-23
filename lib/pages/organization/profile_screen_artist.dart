import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/model/orgmodel/artist_details_data.dart';
import 'package:casting/pages/organization/get_artist_videos.dart';
import 'package:casting/pages/organization/org_artist_album.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/crtificateview.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/utils/web_view.dart';
import 'package:flutter/material.dart';

class ProfileScreenArtist extends StatefulWidget {
  final int artistId;

  const ProfileScreenArtist({
    super.key,
    required this.artistId,
  });

  @override
  State<ProfileScreenArtist> createState() => _ProfileScreenArtistState();
}

class _ProfileScreenArtistState extends State<ProfileScreenArtist> {
  final TextEditingController _messageController = TextEditingController();
  Future<ArtistDetilsData>? _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _fetchProfile();
  }

  Future<ArtistDetilsData> _fetchProfile() async {
    final token = await StorageUtil.getToken('organization');
    return ApiServiceOrg().getArtistProfile(
      context,
      'Token $token',
      widget.artistId,
    );
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      showCustomSnackBar(context, "Please enter a message.");
      return;
    }

    final token = await StorageUtil.getToken('organization');
    await ApiServiceOrg().orgMessagetoArtist(
      context,
      'Token $token',
      widget.artistId,
      message,
    );

    _messageController.clear();
    Navigator.pop(context);
    showCustomSnackBar(context, "Message sent successfully!");
  }

  // ---------------- UI HELPERS ----------------

  String _safeValue(String? value) =>
      (value == null || value.isEmpty) ? 'N/A' : value;

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.amberAccent),
        const SizedBox(width: 6),
        Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _detailRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  Widget _chipList(List<String> items, String emptyText) {
    if (items.isEmpty) {
      return Text(emptyText, style: const TextStyle(color: Colors.grey));
    }
    return Wrap(
      spacing: 8,
      children: items
          .map((e) => Chip(
                backgroundColor: Colors.black,
                label: Text(e, style: const TextStyle(color: Colors.white)),
              ))
          .toList(),
    );
  }

  // ---------------- MAIN BUILD ----------------

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: FutureBuilder<ArtistDetilsData>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: const AppLoadbar());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final response = snapshot.data;
          if (response == null) {
            return const Center(child: Text('No profile data found'));
          }
          final profile = response.data;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // -------- HEADER IMAGE --------

                Stack(
                  children: [
                    /// IMAGE
                    CachedNetworkImage(
                      imageUrl: profile.profilePic,
                      height:
                          height / 2.5 + topPadding, // 👈 include status bar
                      width: double.infinity,
                      fit: BoxFit.cover,
                      memCacheHeight: 600,
                      placeholder: (_, __) => Container(
                        color: Colors.grey.shade300,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.person_outline,
                          size: 100,
                          color: Colors.grey,
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: Colors.grey.shade300,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.person_outline,
                          size: 100,
                          color: Colors.grey,
                        ),
                      ),
                    ),

                    /// BACK BUTTON
                    Positioned(
                      top: topPadding + 12, // 👈 THIS IS THE FIX
                      left: 12,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          // Navigator.of(context).pushAndRemoveUntil(
                          //   MaterialPageRoute(builder: (_) => HomeScreenOrg()),
                          //   (_) => false,
                          // );
                        },
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.75),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.12),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios,
                            size: 20,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // -------- DETAILS --------
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.fullname,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 5),
                      Text(profile.location),
                      const SizedBox(height: 10),
                      Text(profile.bio),
                      const SizedBox(height: 20),
                      _detailRow('Email', _safeValue(profile.email)),
                      const SizedBox(height: 10),
                      _detailRow('Age', _safeValue(profile.age)),
                      const SizedBox(height: 10),
                      _detailRow('Height', _safeValue(profile.height)),
                      const SizedBox(height: 10),
                      _detailRow('Weight', _safeValue(profile.weight)),
                      const SizedBox(height: 10),
                      _detailRow('Gender', _safeValue(profile.gender)),
                      const SizedBox(height: 20),
                      _sectionTitle('Interests', Icons.star),
                      const SizedBox(height: 10),
                      _chipList(
                        profile.intersts.map((e) => e.name).toList(),
                        'No interests available',
                      ),
                      const SizedBox(height: 20),
                      _sectionTitle('Languages', Icons.language),
                      const SizedBox(height: 10),
                      _chipList(
                        profile.languages.map((e) => e.name).toList(),
                        'No languages available',
                      ),
                      const SizedBox(height: 20),
                      _sectionTitle('Reels', Icons.camera_alt),
                      const SizedBox(height: 10),
                      _buildReelButtons(),
                      const SizedBox(height: 20),
                      _sectionTitle(
                          'Certifications', Icons.circle_notifications),
                      const SizedBox(height: 10),
                      _buildCertificate(profile.certifications),
                      const SizedBox(height: 20),
                      _sectionTitle('References', Icons.link),
                      const SizedBox(height: 10),
                      _buildReference(profile.references),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _sectionTitle(
                              'MAA Association Member', Icons.card_membership),
                          const Spacer(),
                          Switch(
                            value: profile.membership,
                            onChanged: (value) {
                              // handle change
                            },
                            activeColor: Colors.white, // thumb ON
                            activeTrackColor: Colors.amber, // track ON
                            inactiveThumbColor: Colors.white, // thumb OFF
                            inactiveTrackColor: Colors.grey, // track OFF
                          )

                          // Switch(
                          //   value: profile.membership,
                          //   onChanged: null,
                          // )
                        ],
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: EdgeInsets.only(
                            bottom: MediaQuery.of(context).viewPadding.bottom),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.chat),
                            label: const Text(
                              'Send Message',
                              style: TextStyle(color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(50),
                              ),
                            ),
                            onPressed: _openMessageDialog,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------- EXTRA UI ----------------

  Widget _buildReelButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.movie),
            label: const Text('My Album'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OrgArtistAlbum(artistId: widget.artistId),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.video_library),
            label: const Text('My Videos'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GetAristVideos(artistId: widget.artistId),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCertificate(String value) {
    if (value.isEmpty) {
      return const Text('No certifications available',
          style: TextStyle(color: Colors.grey));
    }
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CertificateView(filePath: value),
        ),
      ),
      child: Text(value,
          style: const TextStyle(
              color: Colors.blue, decoration: TextDecoration.underline)),
    );
  }

  Widget _buildReference(String value) {
    if (value.isEmpty) {
      return const Text('No references available',
          style: TextStyle(color: Colors.grey));
    }
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WebViewScreen(url: value),
        ),
      ),
      child: Text(value,
          style: const TextStyle(
              color: Colors.blue, decoration: TextDecoration.underline)),
    );
  }

  void _openMessageDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Send Message'),
        content: TextField(
          controller: _messageController,
          maxLines: 3,
          maxLength: 300,
          decoration: const InputDecoration(
            hintText: 'Enter message',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(onPressed: _sendMessage, child: const Text('Send')),
        ],
      ),
    );
  }
}
